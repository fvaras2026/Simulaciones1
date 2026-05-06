SQL_EXPORT_BIENES_COMUNES = r'''
select concat(
           base.rol_predio,
           substr(b1.rol_bien_comun, 6, 10),
           lpad(cast(round(b1.factor_prorrateo * 1000000) as char), 7, '0'),
           lpad(coalesce(substr(b2.rol_bien_comun, 6, 10), '0'), 10, '0'),
           lpad(cast(round(coalesce(b2.factor_prorrateo, 0) * 1000000) as char), 7, '0')
       ) data
  from (
select bc.id_catastro,
       bc.rol_predio,
       min(bc.rol_bien_comun) bc1,
       max(bc.rol_bien_comun) bc2
  from av30_proceso.proceso s
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 group by bc.rol_predio) base
  join av30_catastro.bien_comun b1
        on b1.id_catastro = base.id_catastro
       and b1.rol_predio = base.rol_predio
       and b1.rol_bien_comun = base.bc1
  left join av30_catastro.bien_comun b2
        on b2.id_catastro = base.id_catastro
       and b2.rol_predio = base.rol_predio
       and b2.rol_bien_comun = base.bc2
       and base.bc2 > base.bc1
 order by 1
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_CARTAS_1_BAK = r'''
-- parte 1: predios independientes, predios padres (join contribucion)
select concat(
           prc.rol,
           prc.cod_comuna,
           prc.manzana,
           prc.num_predio,
           rpad(substr(cmn.nombre, 1, 40), 40, ' '),
           case when pro.propietario is null and (trim(coalesce(prc.propietario, '')) = '' or trim(prc.propietario) like '---%---')
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(pro.propietario, prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(coalesce(prc.cod_destino, ' '), 2, ' '),
           rpad(substr(coalesce(dst.nombre, ' '), 1, 25), 25, ' '),
           lpad(substr(coalesce(prc.rut_propietario_num, '0'), 1, 9), 9, '0'),
           coalesce(prc.rut_propietario_dv, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) as char), 15, '0'),
           car.tipo_carta,
           lpad(cast(round((coalesce(case when cs.bam_aplica = 1
                                          then cs.neta_bam
                                          else sag.cuota_semestral
                                     end, 
                                     0) +
                            coalesce(cs.adicional, 0) +
                            coalesce(cs.sobretasa, 0)
                           ) / 2.0
                          ) as char
                    ), 13, '0'),
           rpad(case when eac.serie = 'A' then coalesce(tcm.nombre2, ' ') else ' ' end, 25, ' '),                            -- tipo camino
           lpad(cast(case when eac.serie = 'A' then coalesce(round(prc.distancia_a_camino), 0) else 0 end as char), 3, '0'), -- distancia a camino
           lpad(cast(round(case when eac.serie = 'A' then 1 - coalesce(fc.factor, 1) else 0 end * 10000) as char), 4, '0')     -- % rebaja por distancia a camino
       ) data
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac eac
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_catastro = s.id_catastro
       and prc.tipo in ('RI', 'RP') 
  join av30_simulacion.predio pre
        on pre.id_proceso = sav.id
       and pre.rol = prc.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = sav.id
       and a.rol = prc.rol
  join av30_simulacion.carta car
        on car.id_proceso = s.id
       and car.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = pre.cod_comuna
  left join av30_catastro.propietario pro
        on pro.rol = prc.rol
  left join av30_general.destino dst
        on dst.codigo = prc.cod_destino
  -- left join av30_param_suelo.tipo_camino tcm 
  --       on tcm.codigo = prc.tipo_camino 
  left join av30_param_suelo.tipo_camino_map tcmm
        on tcmm.codigo1 = prc.tipo_camino 
  left join av30_param_suelo.tipo_camino tcm 
        on tcm.codigo = tcmm.codigo2 
  left join av30_simulacion.predio_factor fc
        on fc.id_proceso = s.id_avaluo
       and fc.rol = pre.rol 
       and fc.cod_factor = 'RECAM'
  left join av30_simulacion.cuota_base cb
        on cb.id_proceso = s.id
       and cb.rol = prc.rol
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = s.id
       and sag.rol = prc.rol
  left join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id
       and cs.rol = prc.rol
       and cs.cuota = 1
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 union all
-- parte 2: predios hijos
select concat(
           par.rol,
           par.cod_comuna,
           par.manzana,
           par.num_predio,
           rpad(substr(cmn.nombre, 1, 40), 40, ' '),
           case when trim(coalesce(prc.propietario, '')) = '' or trim(prc.propietario) like '---%---'
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(coalesce(par.cod_destino, ' '), 2, ' '),
           rpad(substr(coalesce(dst.nombre, ' '), 1, 25), 25, ' '),
           lpad(substr(coalesce(prc.rut_propietario_num, '0'), 1, 9), 9, '0'),
           coalesce(prc.rut_propietario_dv, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo, 0)) as char), 15, '0'),
           '77',                 -- num carta
           lpad('0', 13, '0'),
           rpad(case when eac.serie = 'A' then coalesce(tc.nombre2, ' ') else ' ' end, 25, ' '),                             -- tipo camino
           lpad(cast(case when eac.serie = 'A' then coalesce(round(prc.distancia_a_camino), 0) else 0 end as char), 3, '0'), -- distancia a camino
           lpad(cast(round(case when eac.serie = 'A' then 1 - coalesce(fc.factor, 1) else 0 end * 10000) as char), 4, '0')     -- % rebaja por distancia a camino
       ) data
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_catastro = s.id_catastro
       and prc.tipo = 'RP' 
  join av30_catastro.predio par
        on par.id_catastro = s.id_catastro
       and par.tipo = 'PA'
       and par.rol_padre = prc.rol
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = par.rol
  join av30_general.comuna cmn
        on cmn.codigo = par.cod_comuna
  left join av30_general.destino dst
        on dst.codigo = par.cod_destino
  -- left join av30_param_suelo.tipo_camino tc 
  --       on tc.codigo = prc.tipo_camino 
  left join av30_param_suelo.tipo_camino_map tcmm
        on tcmm.codigo1 = prc.tipo_camino 
  left join av30_param_suelo.tipo_camino tc 
        on tc.codigo = tcmm.codigo2 
  left join av30_simulacion.predio_factor fc
        on fc.id_proceso = s.id_avaluo
       and fc.rol = par.rol 
       and fc.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 union all
-- parte 3: bienes comunes
select concat(
           prc.rol,
           prc.cod_comuna,
           prc.manzana,
           prc.num_predio,
           rpad(substr(cmn.nombre, 1, 40), 40, ' '),
           case when trim(coalesce(prc.propietario, '')) = '' or trim(prc.propietario) like '---%---'
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(coalesce(prc.cod_destino, ' '), 2, ' '),
           rpad(substr(coalesce(dst.nombre, ' '), 1, 25), 25, ' '),
           lpad(substr(coalesce(prc.rut_propietario_num, '0'), 1, 9), 9, '0'),
           coalesce(prc.rut_propietario_dv, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo, 0)) as char), 15, '0'),
           '88',                 -- num carta
           lpad('0', 13, '0'),
           rpad(case when eac.serie = 'A' then coalesce(tc.nombre2, ' ') else ' ' end, 25, ' '),                             -- tipo camino
           lpad(cast(case when eac.serie = 'A' then coalesce(round(prc.distancia_a_camino), 0) else 0 end as char), 3, '0'), -- distancia a camino
           lpad(cast(round(case when eac.serie = 'A' then 1 - coalesce(fc.factor, 1) else 0 end * 10000) as char), 4, '0')     -- % rebaja por distancia a camino
       ) data
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_catastro = s.id_catastro
       and prc.tipo = 'BC' 
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = prc.cod_comuna
  left join av30_general.destino dst
        on dst.codigo = prc.cod_destino
  -- left join av30_param_suelo.tipo_camino tc 
  --       on tc.codigo = prc.tipo_camino 
  left join av30_param_suelo.tipo_camino_map tcmm
        on tcmm.codigo1 = prc.tipo_camino 
  left join av30_param_suelo.tipo_camino tc 
        on tc.codigo = tcmm.codigo2 
  left join av30_simulacion.predio_factor fc
        on fc.id_proceso = s.id_avaluo
       and fc.rol = prc.rol 
       and fc.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by 1
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_CARTAS_1 = r'''
select concat(
           t.rol_cnp,
           t.cod_comuna_actual,
           t.manzana_actual,
           t.num_predio_actual,
           rpad(substr(cmn.nombre, 1, 40), 40, ' '),
           case when pro.propietario is null and (trim(coalesce(t.propietario, '')) = '' or trim(t.propietario) like '---%---')
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(pro.propietario, t.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(coalesce(t.cod_destino, ' '), 2, ' '),
           rpad(substr(coalesce(dst.nombre, ' '), 1, 25), 25, ' '),
           lpad(substr(coalesce(t.rut_propietario_num, '0'), 1, 9), 9, '0'),
           coalesce(t.rut_propietario_dv, '0'),
           lpad(cast(round(coalesce(ipc.factor_actualizacion, 1) * coalesce(t.avaluo, 0)) as char), 15, '0'),
           lpad(t.tipo_carta, 2, '0'),
           lpad(cast(t.cuota_trimestral as char), 13, '0'),
           rpad(coalesce(tcm.nombre2, ' '), 25, ' '),                                             -- tipo camino
           lpad(cast(coalesce(round(t.distancia_a_camino), 0) as char), 3, '0'),                  -- distancia a camino
           lpad(cast(round(1 - coalesce(t.factor_distancia_camino, 1) * 10000) as char), 4, '0'), -- % rebaja por distancia a camino
           -- avaluo construccion medible en m3 (clases OB, W, SA, SB, EA, EB)
           -- 1. avaluo lineas construccion medibles en m3
           lpad(cast(coalesce(t.avaluo_construccion_m3, 0) as char), 15, '0'),
           -- 2. avaluo prorrateado BC 1
           lpad(cast(coalesce(t.avaluo_bc1, 0) as char), 15, '0'),
           -- 3. avaluo prorrateado BC 2
           lpad(cast(coalesce(t.avaluo_bc2, 0) as char), 15, '0'),
           -- 4. ubicacion (rural, urbano, extension urbana)
           rpad(case t.cod_ubicacion
                    when 'E' then 'EXTENSION URBANA'
                    when 'R' then 'RURAL'
                    when 'U' then 'URBANA'
                    else '*' 
                end, 16, ' ')
       ) data
  from (
-- parte 1: predios independientes, predios padres
select s.id as id_proceso,
       s.id_param_proceso,
       s.eac,
       p.rol_cnp,
       p.cod_comuna_actual,
       p.manzana_actual,
       p.num_predio_actual,
       p.propietario,
       p.cod_destino,
       coalesce(p.cod_ubicacion_simulacion, p.cod_ubicacion_vigente) as cod_ubicacion,
       p.rut_propietario_num,
       p.rut_propietario_dv,
       p.tipo_camino,
       p.distancia_a_camino,
       p.factor_distancia_camino,
       p.avaluo_construccion_m3,
       p.avaluo_bc1,
       p.avaluo_bc2,
       p.avaluo,
       round((coalesce(case when p.bam_aplica = 1
                            then p.cuota_neta_1
                            else p.cuota_neta
                       end, 
                       0) +
              coalesce(p.cuota_adicional_1, 0) +
              coalesce(p.sobretasa_1, 0)
             ) / 2.0) as cuota_trimestral,
       p.tipo_carta
  from av30_proceso.proceso s
  join av30_result.predio p
        on p.id_proceso = s.id
       and p.tipo in ('RI', 'RP') 
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 union all
-- parte 2: predios hijos
select s.id as id_proceso,
       s.id_param_proceso,
       s.eac,
       h.rol_cnp,
       h.cod_comuna_actual,
       h.manzana_actual,
       h.num_predio_actual,
       p.propietario,
       h.cod_destino,
       coalesce(h.cod_ubicacion_simulacion, h.cod_ubicacion_vigente) as cod_ubicacion,
       p.rut_propietario_num,
       p.rut_propietario_dv,
       p.tipo_camino,
       p.distancia_a_camino,
       p.factor_distancia_camino,
       h.avaluo_construccion_m3,
       h.avaluo_bc1,
       h.avaluo_bc2,
       h.avaluo,
       0 as cuota_trimestral,
       '77' as tipo_carta
  from av30_proceso.proceso s
  join av30_result.predio p
        on p.id_proceso = s.id
       and p.tipo = 'RP' 
  join av30_result.predio h
        on h.id_proceso = s.id
       and h.tipo = 'PA'
       and h.rol_cnp_padre = p.rol_cnp
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 union all
-- parte 3: bienes comunes
select s.id as id_proceso,
       s.id_param_proceso,
       s.eac,
       p.rol_cnp,
       p.cod_comuna_actual,
       p.manzana_actual,
       p.num_predio_actual,
       p.propietario,
       p.cod_destino,
       coalesce(p.cod_ubicacion_simulacion, p.cod_ubicacion_vigente) as cod_ubicacion,
       p.rut_propietario_num,
       p.rut_propietario_dv,
       p.tipo_camino,
       p.distancia_a_camino,
       p.factor_distancia_camino,
       p.avaluo_construccion_m3,
       0 as avaluo_bc1,
       0 as avaluo_bc2,
       p.avaluo,
       0 as cuota_trimestral,
       '88' as tipo_carta
  from av30_proceso.proceso s
  join av30_result.predio p
        on p.id_proceso = s.id
       and p.tipo = 'BC' 
 where s.eac = {eac}
   and s.simulacion = {simulacion}
) t
  join av30_proceso.param_proceso pp 
        on pp.id = t.id_param_proceso
  join av30_proceso.eac eac
        on eac.eac = t.eac
  join av30_general.comuna cmn
        on cmn.codigo = t.cod_comuna_actual 
  left join av30_catastro.propietario pro
        on pro.rol = t.rol_cnp
  left join av30_general.destino dst
        on dst.codigo = t.cod_destino
  left join av30_param_suelo.tipo_camino_map tcmm
        on tcmm.codigo1 = t.tipo_camino 
  left join av30_param_suelo.tipo_camino tcm 
        on tcm.codigo = tcmm.codigo2
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac destino a moneda actual
        on ipc.moneda1 = eac.moneda
       and ipc.moneda2 = pp.moneda_simulacion
 order by 1
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_CARTAS_2_BAK = r'''
select concat(
           rol_cnp,
           lpad(cast(round(ipc_sim * coalesce(avaluo_terreno, 0)) as char), 15, '0'),
           lpad(cast(round(ipc_sim * (coalesce(avaluo_construccion_patronal, 0) + coalesce(avaluo_construccion_no_patronal, 0))) as char), 15, '0'),
           lpad(cast(round(case when serie = 'A'
                               then least(ipc_sim * coalesce(avaluo_construccion_patronal, 0), 
                                          ipc_bcp * coalesce(beneficio_casa_patronal, 0))
                               else ipc_sim * coalesce(avaluo_bienes_comunes, 0)
                           end
                          ) as char), 15, '0'),
           lpad(cast(round(ipc_sim * coalesce(avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(ipc_sim * (coalesce(avaluo, 0) - coalesce(avaluo_exento, 0))) as char), 15, '0'),
           lpad(cast(round(100 * coalesce(superficie_terreno, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(superficie_construccion, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(volumen_construccion, 0)) as char), 12, '0'),
           rpad(substr(coalesce(direccion, ' '), 1, 40), 40, ' '),
           lpad(cast(case when ano_vigencia_desde < ano_eac 
                          then round(ipc_vig * avaluo_vigente) 
                          else 0
                     end as char), 15, '0'),
           lpad(cast(case when ano_vigencia_desde < ano_eac 
                          then round(coalesce(cuota_total_vigente, 0) / 2.0) 
                          else 0
                     end as char), 13, '0'),
           case when bam_aplica = 1                       then '4'
                when afecto = 0 
                  or damnificado = 0
                  or round(ipc_sim * avaluo) >= 200000000 then cast(tipo_sne as char)
                when serie = 'A' 
                 and tipo_sne = 0                         then '1'
                when serie = 'N' 
                 and tipo_sne in (1,2,3)                  then cast(tipo_sne + 5 as char)
                else                                           cast(tipo_sne as char)
           end
       ) data
  from (
-- parte 1: predios independientes, predios padres
select p.rol_cnp,
       eac.serie,
       eac.ano as ano_eac,
       coalesce(p.cod_ubicacion_simulacion, p.cod_ubicacion_vigente) as cod_ubicacion,
       pp.beneficio_casa_patronal,
       coalesce(dir.direccion, p.direccion) as direccion,
       p.ano_vigencia_desde,
       p.superficie_terreno,
       p.superficie_construccion,
       p.volumen_construccion,
       case when eac.serie = 'A'                                          then 0
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PA' then 2 -- propiedad abandonada
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PL' then 3 -- pozo lastrero
            when sne.rol is not null                                      then 1 -- SNE
            else                                                               0 -- no SNE
       end as tipo_sne,
       p.avaluo_vigente,
       -- av30_catastro.cuota esta en moneda actual, por ahora no es necesario IPC, ordenar esto!
       p.cuota_total_vigente,
       p.avaluo_terreno,
       case when p.tipo = 'RI' then p.avaluo_construccion_patronal
            when p.tipo = 'RP' then 0
            else                    0
       end as avaluo_construccion_patronal, 
       case when p.tipo = 'RI' then p.avaluo_construccion_no_patronal
            when p.tipo = 'RP' then p.avaluo_construccion
            else                    0
       end as avaluo_construccion_no_patronal, 
       p.avaluo_bienes_comunes,
       p.avaluo, 
       p.avaluo_exento,
       case when p.cuota_total_1 > 0 -- anteriormente se comparaba con un valor minimo
            then 1
            else 0
       end as afecto,
       p.bam_aplica,
       case when dmn.id_param is null then 0 else 1 end as damnificado,
       coalesce(ipc_vig.factor_actualizacion, 1) as ipc_vig,
       coalesce(ipc_sim.factor_actualizacion, 1) as ipc_sim,
       coalesce(ipc_bcp.factor_actualizacion, 1) as ipc_bcp
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_result.predio p
        on p.id_proceso = s.id
       and p.tipo in ('RI', 'RP') 
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  left join av30_catastro.direccion dir
        on dir.rol = p.rol_cnp
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = p.rol_cnp
  left join av30_param_predio.damnificado dmn
        on dmn.id_param = s.id_param_damnificado
       and dmn.rol = p.rol_cnp
  left join av30_general.cambio_moneda ipc_vig -- cambio moneda desde eac origen a moneda actual
        on ipc_vig.moneda1 = eab.moneda
       and ipc_vig.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_cvm -- cambio moneda cuota vig minima a moneda actual
        on ipc_cvm.moneda1 = pp.moneda_cuota_vigente_minima
       and ipc_cvm.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_bcp -- cambio moneda beneficio casa patronal a moneda actual
        on ipc_bcp.moneda1 = pp.moneda_beneficio_casa_patronal
       and ipc_bcp.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 union all
-- parte 2: predios hijos
select h.rol_cnp,
       eac.serie,
       eac.ano as ano_eac,
       coalesce(h.cod_ubicacion_simulacion, h.cod_ubicacion_vigente, 
                p.cod_ubicacion_simulacion, p.cod_ubicacion_vigente) as cod_ubicacion,
       pp.beneficio_casa_patronal,
       coalesce(dir.direccion, p.direccion) as direccion,
       h.ano_vigencia_desde,
       h.superficie_terreno,
       h.superficie_construccion,
       h.volumen_construccion,
       case when eac.serie = 'A'                                          then 0
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PA' then 2 -- propiedad abandonada
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PL' then 3 -- pozo lastrero
            when sne.rol is not null                                      then 1 -- SNE
            else                                                               0 -- no SNE
       end as tipo_sne,
       h.avaluo_vigente,
       0 as monto_cuota_vigente,
       h.avaluo_terreno,
       h.avaluo_construccion_patronal, 
       h.avaluo_construccion_no_patronal,
       h.avaluo_bienes_comunes,
       h.avaluo, 
       h.avaluo_exento,
       0 as afecto,
       0 as bam_aplica,
       case when dmn.id_param is null then 0 else 1 end as damnificado,
       coalesce(ipc_vig.factor_actualizacion, 1) as ipc_vig,
       coalesce(ipc_sim.factor_actualizacion, 1) as ipc_sim,
       coalesce(ipc_bcp.factor_actualizacion, 1) as ipc_bcp
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_result.predio p
        on p.id_proceso = s.id
       and p.tipo = 'RP' 
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  join av30_result.predio h
        on h.id_proceso = s.id
       and h.tipo = 'PA'
       and h.rol_cnp_padre = p.rol_cnp
  left join av30_catastro.direccion dir
        on dir.rol = p.rol_cnp
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = p.rol_cnp
  left join av30_param_predio.damnificado dmn
        on dmn.id_param = s.id_param_damnificado
       and dmn.rol = p.rol_cnp
  left join av30_general.cambio_moneda ipc_vig -- cambio moneda desde eac origen a moneda actual
        on ipc_vig.moneda1 = eab.moneda
       and ipc_vig.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_bcp -- cambio moneda beneficio casa patronal a moneda actual
        on ipc_bcp.moneda1 = pp.moneda_beneficio_casa_patronal
       and ipc_bcp.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 union all
-- parte 3: bienes comunes
select p.rol_cnp,
       eac.serie,
       eac.ano as ano_eac,
       coalesce(p.cod_ubicacion_simulacion, p.cod_ubicacion_vigente) as cod_ubicacion,
       pp.beneficio_casa_patronal,
       coalesce(dir.direccion, p.direccion) as direccion,
       p.ano_vigencia_desde,
       p.superficie_terreno,
       p.superficie_construccion,
       p.volumen_construccion,
       case when eac.serie = 'A'                                          then 0
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PA' then 2 -- propiedad abandonada
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PL' then 3 -- pozo lastrero
            when sne.rol is not null                                      then 1 -- SNE
            else                                                               0 -- no SNE
       end as tipo_sne,
       p.avaluo_vigente,
       0 as monto_cuota_vigente,
       p.avaluo_terreno,
       0 as avaluo_construccion_patronal,                        -- TODO: revisar, tal vez habria que ver construccion patronal!
       p.avaluo_construccion as avaluo_construccion_no_patronal, -- TODO: revisar, tal vez habria que ver construccion no patronal!
       0 as avaluo_bienes_comunes,
       p.avaluo, 
       p.avaluo_exento,
       0 as afecto,
       0 as bam_aplica,
       case when dmn.id_param is null then 0 else 1 end as damnificado,
       coalesce(ipc_vig.factor_actualizacion, 1) as ipc_vig,
       coalesce(ipc_sim.factor_actualizacion, 1) as ipc_sim,
       0 as ipc_bcp -- beneficio casa patronal no aplica para bienes comunes
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_result.predio p
        on p.id_proceso = s.id
       and p.tipo = 'BC' 
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  left join av30_catastro.direccion dir
        on dir.rol = p.rol_cnp
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = p.rol_cnp
  left join av30_param_predio.damnificado dmn
        on dmn.id_param = s.id_param_damnificado
       and dmn.rol = p.rol_cnp
  left join av30_general.cambio_moneda ipc_vig -- cambio moneda desde eac origen a moneda actual
        on ipc_vig.moneda1 = eab.moneda
       and ipc_vig.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
) t
 order by 1
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_CARTAS_2 = r'''
select concat(
           rol_cnp,
           lpad(cast(coalesce(avaluo_terreno, 0) as char), 15, '0'),
           lpad(cast(coalesce(avaluo_construccion_patronal, 0) + coalesce(avaluo_construccion_no_patronal, 0) as char), 15, '0'),
           lpad(cast(round(case when serie = 'A'
                               then least(coalesce(avaluo_construccion_patronal, 0), 
                                          coalesce(beneficio_casa_patronal, 0))
                               else coalesce(avaluo_bienes_comunes, 0)
                           end
                          ) as char), 15, '0'),
           lpad(cast(coalesce(avaluo_exento, 0) as char), 15, '0'),
           lpad(cast(coalesce(avaluo, 0) - coalesce(avaluo_exento, 0) as char), 15, '0'),
           lpad(cast(round(100 * coalesce(superficie_terreno, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(superficie_construccion, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(volumen_construccion, 0)) as char), 12, '0'),
           rpad(substr(coalesce(direccion, ' '), 1, 40), 40, ' '),
           lpad(cast(case when ano_vigencia_desde < ano_eac 
                          then round(ipc_vig * avaluo_vigente) 
                          else 0
                     end as char), 15, '0'),
           lpad(cast(case when ano_vigencia_desde < ano_eac 
                          then round(coalesce(cuota_total_vigente, 0) / 2.0) 
                          else 0
                     end as char), 13, '0'),
           case when bam_aplica = 1      then '4'
                when afecto = 0 
                  or damnificado = 0
                  or avaluo >= 200000000 then cast(tipo_sne as char)
                when serie = 'A' 
                 and tipo_sne = 0        then '1'
                when serie = 'N' 
                 and tipo_sne in (1,2,3) then cast(tipo_sne + 5 as char)
                else                          cast(tipo_sne as char)
           end
       ) data
  from (
select p.rol_cnp,
       eac.serie,
       eac.ano as ano_eac,
       coalesce(p.cod_ubicacion_simulacion, 
                padre.cod_ubicacion_simulacion, 
                p.cod_ubicacion_vigente,
                padre.cod_ubicacion_vigente) as cod_ubicacion,
       pp.beneficio_casa_patronal,
       coalesce(dir.direccion, padre.direccion, p.direccion) as direccion,
       p.ano_vigencia_desde,
       p.superficie_terreno,
       p.superficie_construccion,
       p.volumen_construccion,
       case when eac.serie = 'A'                                          then 0
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PA' then 2 -- propiedad abandonada
            when sne.rol is not null and coalesce(p.tipo_sne, '_') = 'PL' then 3 -- pozo lastrero
            when sne.rol is not null                                      then 1 -- SNE
            else                                                               0 -- no SNE
       end as tipo_sne,
       p.avaluo_vigente,
       case when p.tipo in ('RI', 'RP') then coalesce(p.cuota_total_vigente, 0) else 0 end as cuota_total_vigente,
       p.avaluo_terreno,
       case when p.tipo = 'RP' then 0 else p.avaluo_construccion_patronal end as avaluo_construccion_patronal, 
       case when p.tipo = 'RP' then p.avaluo_construccion else p.avaluo_construccion_no_patronal end as avaluo_construccion_no_patronal, 
       p.avaluo_bienes_comunes,
       p.avaluo, 
       p.avaluo_exento,
       case when p.cuota_total_1 > 0 -- anteriormente se comparaba con un valor minimo
            then 1
            else 0
       end as afecto,
       p.bam_aplica,
       case when dmn.id_param is null then 0 else 1 end as damnificado,
       coalesce(ipc_vig.factor_actualizacion, 1) as ipc_vig
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_result.predio p
        on p.id_proceso = s.id
  left join av30_result.predio padre
        on p.tipo = 'PA'
       and padre.id_proceso = s.id
       and padre.rol_cnp = p.rol_cnp_padre
       and padre.tipo = 'RP'
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  left join av30_catastro.direccion dir
        on dir.rol = coalesce(padre.rol_cnp, p.rol_cnp)
  left join av30_param_predio.sne sne
        on sne.id_param = s.id_param_sne
       and sne.rol = coalesce(padre.rol_cnp, p.rol_cnp)
  left join av30_param_predio.damnificado dmn
        on dmn.id_param = s.id_param_damnificado
       and dmn.rol = coalesce(padre.rol_cnp, p.rol_cnp)
  left join av30_general.cambio_moneda ipc_vig -- cambio moneda desde eac origen a moneda actual
        on ipc_vig.moneda1 = eab.moneda
       and ipc_vig.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_GIRO = r'''
select concat(
         p.rol,
         lpad(cast(coalesce(cs.cuota, 1) + 9 as char), 3, '0'),                   -- correl
         cast(coalesce(cs.cuota, 1) as char),                                     -- orden_rol
         case when coalesce(cs.cuota, 1) mod 2 = 1 then '1 Y 2' else '3 Y 4' end, -- glosa
         eac.ano + floor((coalesce(cs.cuota, 1) - 1) / 2),                        -- ano cuota
         lpad(cast(coalesce(round(cs.neta      / 2.0), 0) as char), 13, '0'),     -- neta
         lpad(cast(coalesce(round(cs.adicional / 2.0), 0) as char), 13, '0'),     -- sobretasa bfiscal
         lpad(cast(coalesce(round(cs.sobretasa / 2.0), 0) as char), 13, '0'),     -- sobretasa
         lpad(cast(coalesce(round(cs.total     / 2.0), 0) as char), 13, '0')      -- cuota
       )
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1 -- cuota 1, para tomar de aca la indicacion de alza gradual
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
  left join av30_simulacion.cuota_semestral cs
        on cs.id_proceso = s.id
       and cs.rol = p.rol
       and (cs.cuota = 1 or
            (coalesce(p.ano_vigencia_desde, 0) <= coalesce(eac.ano, 3000) and cs1.alza_gradual_aplica = 1) -- cuotas 2 en adelante, solo se exportan cuando hay alza gradual
           ) 
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by p.rol, cs.cuota
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_LINEAS_CONSTRUCCION = r'''
select concat(
           lin.rol,
           'C',
           lpad(cast(lin.num_linea as char), 4, '0'),
           rpad(coalesce(lin.cod_clase, ' '), 2, ' '),
           cast(coalesce(lin.calidad, 0) as char),
           rpad(coalesce(lin.cod_condicion, ' '), 2, ' '),
           lpad(coalesce(lin.ano_construccion, '0'), 4, '0'),
           coalesce(lin.cod_destino, ' '),
           -- superficie
           lpad(cast(coalesce(cast(case when coalesce(cld.unidad, 'm2') = 'm2' then lin.superficie else 0 end as unsigned), 0) as char), 7, '0'),
           -- volumen
           lpad(cast(coalesce(cast(case when cld.unidad = 'm3' then lin.superficie else 0 end as unsigned), 0) as char), 7, '0'),
           lpad(cast(round(100 * coalesce(lic.factor_condicion, 1)) as char), 5, '0'),
           lpad(cast(round(1000 * coalesce(lic.factor_depreciacion, 1)) as char), 6, '0'),
           case when eac.serie = 'N'
               then concat(
                       lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo, 0)) as char), 15, '0'),
                       lpad(cast(coalesce(lin.numero_piso, 0) as char), 3, '0'),
                       lpad(cast(round(100 * coalesce(lic.factor_otros, 1)) as char), 4, '0'),
                       lpad(cast(round(100 * coalesce(lic.factor_guia_comercial, 1)) as char), 4, '0'),
                       lpad(cast(round(100 * coalesce(lic.factor_corrector_comercial, 1)) as char), 4, '0'))
               else ''
           end 
       ) data
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp 
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.linea lin
        on lin.id_catastro = sav.id_catastro
       and lin.tipo_construccion = 1
  join av30_simulacion.linea_construccion lic
        on lic.id_proceso = sav.id
       and lic.rol = lin.rol
       and lic.num_linea = lin.num_linea
  join av30_simulacion.linea_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = lin.rol
       and ava.tipo = lin.tipo
       and ava.num_linea = lin.num_linea
  left join av30_general.clase_definicion cld
        on cld.cod_clase = lin.cod_clase
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by lin.rol,
       lin.num_linea
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_LINEAS_SUELO = r'''
select concat(
       p.rol,
       'S',
       lpad(cast(l.num_linea as char), 4, '0'),
       rpad(coalesce(cs.nombre, l.cod_clase, ''), 25, ' '),
       lpad(coalesce(l.sector, ''), 2, '0'),
       lpad(coalesce(l.cod_exencion, ''), 3, '0'),
       rpad(coalesce(ex.nombre, ''), 25, ' '),
       lpad(round(coalesce(ex.factor, 0) * 100), 5, '0'),
       lpad(cast(round(l.superficie * 100) as char),  12, '0')
       )
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac  eac
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  left join av30_param_suelo.clase_suelo cs
        on cs.codigo = l.cod_clase
  -- left join av30_general.exencion ex 
  left join av30_param_predio.exencion ex 
        on ex.id_param = s.id_param_exencion
       and ex.tipo = 'P'
       and ex.codigo = l.cod_exencion 
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by 1
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_LINEAS_TERRENO = r'''
select concat(
           l.rol,
           'T',
           lpad(cast(l.num_linea as char), 4, '0'),
           lpad(coalesce(ls.cod_ah, ' '), 6, ' '),
           lpad(cast(round(coalesce(ls.frente, l.frente, 0) * 100) as char), 6, '0'),
           lpad(cast(round(coalesce(t.factor_guia_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(t.factor_corrector_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(l.superficie, 0) * 100) as char), 12, '0'),
           lpad(cast(coalesce(l.fondo, 0) as char), 9, '0'),
           lpad(cast(round(coalesce(ipc.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(t.factor_superficie, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(t.factor_frente_fondo, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(t.factor_altura, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(t.factor_excepcion, 1) * 100) as char), 3, '0')
       ) data
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.tipo_terreno = 1
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = l.rol 
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id_avaluo
       and t.rol = l.rol 
       and t.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac destino a moneda actual
        on ipc.moneda1 = eac.moneda
       and ipc.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by l.rol, l.num_linea
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

# version ineficiente, respaldo
_SQL_EXPORT_PADRES_HIJOS_BAK = r'''
select concat(
           rol_padre,
           correl,
           manzana_hijo,
           predio_hijo,
           lpad(cast(avaluo_terreno as char), 15, '0'),
           lpad(cast(avaluo_construccion as char), 15, '0'),
           lpad(cast(avaluo_total as char), 15, '0'),
           lpad(cast(avaluo_exento as char), 15, '0')
       ) data
  from (
select prc.rol_padre,
       lpad(cast((count(p0.rol) + 100) as char), 3, '0') correl,
       substr(prc.rol, 6, 5) manzana_hijo,
       substr(prc.rol, 11, 5) predio_hijo,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo_terreno, 0))      avaluo_terreno,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo_construccion, 0)) avaluo_construccion,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ava.avaluo, 0))              avaluo_total,
       round(coalesce(cam.factor_actualizacion, 1) * coalesce(ave.avaluo_exento, 0))       avaluo_exento
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc
        on prc.id_catastro = sav.id_catastro
       and prc.tipo = 'PA'
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id_avaluo
       and ava.rol = prc.rol
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id_avaluo
       and ave.rol = prc.rol
  left join av30_catastro.predio p0 -- predios hijos anteriores
        on p0.id_catastro = sav.id_catastro
       and p0.tipo = 'PA'
       and p0.rol_padre = prc.rol_padre
       and p0.rol < prc.rol
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 group by prc.rol_padre,
       prc.rol,
       substr(prc.rol, 6, 5),
       substr(prc.rol, 11, 5),
       round(coalesce(cam.factor_actualizacion, 1) * ava.avaluo_terreno),
       round(coalesce(cam.factor_actualizacion, 1) * ava.avaluo_construccion),
       round(coalesce(cam.factor_actualizacion, 1) * ava.avaluo),
       round(coalesce(cam.factor_actualizacion, 1) * ave.avaluo_exento)
) data
 order by 1
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_PADRES_HIJOS = r'''
with s as (
select p.rol as rol_padre,
       h.rol as rol_hijo,
       -- marca el cambio de rol padre
       case when p.rol <> lag(p.rol) over (order by p.rol, h.rol) 
           then 1
           else 0
       end as cambio,
       round(coalesce(ipc.factor_actualizacion, 1) * coalesce(a.avaluo_terreno, 0))      as avaluo_terreno,
       round(coalesce(ipc.factor_actualizacion, 1) * coalesce(a.avaluo_construccion, 0)) as avaluo_construccion,
       round(coalesce(ipc.factor_actualizacion, 1) * coalesce(a.avaluo, 0))              as avaluo_total,
       round(coalesce(ipc.factor_actualizacion, 1) * coalesce(e.avaluo_exento, 0))       as avaluo_exento       
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.tipo = 'RP'
  join av30_catastro.predio h
        on h.id_catastro = s.id_catastro
       and h.rol_padre = p.rol 
       and h.tipo = 'PA'
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = h.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = h.rol
  left join av30_general.cambio_moneda ipc
        on ipc.moneda1 = eac.moneda
       and ipc.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
),
g as (
select s.*,
       -- id grupo rol padre, partiendo en 0
       sum(s.cambio) over (order by s.rol_padre, s.rol_hijo) as id_grupo
  from s
)
select concat(
           g.rol_padre,
           99 + row_number() over (partition by g.id_grupo order by g.rol_padre, g.rol_hijo),
           substr(g.rol_hijo, 6, 10), -- manzana predio hijo
           lpad(cast(g.avaluo_terreno as char), 15, '0'),
           lpad(cast(g.avaluo_construccion as char), 15, '0'),
           lpad(cast(g.avaluo_total as char), 15, '0'),
           lpad(cast(g.avaluo_exento as char), 15, '0')
       ) data
  from g
 order by g.rol_padre, g.rol_hijo
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_ROL_COBRO = r'''
select prc.cod_comuna,
       prc.manzana,
       prc.num_predio,
       rpad(substr(coalesce(trim(coalesce(dir.direccion, prc.direccion)), ' '), 1, 60), 60, ' ') direccion,
       coalesce(prc.cod_destino, ' ') destino,
       coalesce(pre.cod_ubicacion, ' ') ubicacion,
       lpad(cast(round(coalesce(ipc.factor_actualizacion, 1) * coalesce(ava.avaluo, 0)) as char), 15, '0') avaluo,
       lpad(cast(round(coalesce(ipc.factor_actualizacion, 1) * coalesce(ave.avaluo_exento, 0)) as char), 15, '0') avaluo_exento,
       lpad(cast(coalesce(round(cnt.total / 2.0), 0) as char), 15, '0') cuota1,
       lpad(cast(coalesce(round(cnt.total_sin_beneficios / 2.0), 0) as char), 15, '0') sin_alza_gradual,
       cast(coalesce(cnt.alza_gradual_aplica, 0) as char) as alza_gradual,
       '' as dummy -- para agregar un pipe al final
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(s.id_avaluo, s.id)
  join av30_proceso.eac eac
        on eac.eac = sav.eac
  join av30_catastro.predio prc
        on prc.id_catastro = s.id_catastro
       and prc.tipo in ('RI', 'RP')
       -- and prc.ano_vigencia_desde < eac.ano
  left join av30_catastro.direccion dir
        on dir.rol = prc.rol
  join av30_simulacion.predio pre -- predio anterior (catastro)
        on pre.id_proceso = sav.id
       and pre.rol = prc.rol
  left join av30_simulacion.cuota_semestral cnt -- contribuciones simulacion
        on cnt.id_proceso = s.id
       and cnt.rol = prc.rol
       and cnt.cuota = 1
  left join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol 
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id
       and ave.rol = prc.rol 
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac destino a moneda actual
        on ipc.moneda1 = eac.moneda
       and ipc.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by 1, 2, 3
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_SIMLINPRE = r'''
select concat(
           p.rol,
           eac.eac_negocio,
           case when l.tipo_terreno = 1 then 'T'
                when l.tipo_construccion = 1 then 'C'
                else ' '
           end,
           lpad(l.num_linea, 4, '0'),
           lpad(coalesce(a.avaluo, 0), 15, 0),
           lpad(cast(case when l.tipo_construccion = 1 then round(coalesce(lc.factor_depreciacion, 1) * 1000) else 0 end as char), 4, '0'),
           case when eac.serie = 'A' 
               then concat(
                        lpad(coalesce(l.sector, '0'), 2, '0'),
                        rpad(case when l.tipo_terreno = 1 then coalesce(l.cod_clase, ' ') else ' ' end, 3, ' ')
                    )
               else ''
           end,
           case when eac.serie = 'N'
               then concat(
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_guia_terreno, 1) * 100) else 0 end as char), 4, '0'),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_corrector_terreno, 1) * 100) else 0 end as char), 4, '0'),
                        lpad(coalesce(ls.cod_ah, ' '), 6, ' '),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_superficie, 1) * 100) else 0 end as char), 3, '0'),
                        case when l.tipo_terreno = 1 then '100' else '000' end, -- factor frente fondo
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_altura, 1) * 100) else 0 end as char), 3, '0'),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_excepcion, 1) * 100) else 0 end as char), 3, '0'),
                        lpad(coalesce(ls.cod_excepcion, '0'), 2, '0'),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(l.frente, 0) * 100) else 0 end as char), 6, '0')
                    )
               else ''
           end
       )
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea
  left join av30_simulacion.linea_construccion lc 
        on l.tipo_construccion = 1
       and lc.id_proceso = s.id_avaluo 
       and lc.rol = p.rol
       and lc.num_linea = l.num_linea
  left join av30_simulacion.linea_terreno lt
        on l.tipo_terreno = 1
       and lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by 1
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_SIMPREEAC = r'''
select concat(
           p.rol,
           eac.eac_negocio,
           eac.ano,
           '1', -- semestre fin vigencia
           lpad(coalesce(a.avaluo, 0), 15, 0),
           lpad(coalesce(e.avaluo_exento, 0), 15, 0),
           case when e.avaluo_exento = t.avaluo_hasta or (e.avaluo_exento < t.avaluo_hasta and e.avaluo_exento = a.avaluo) then '3'
                when ef.cod_exencion is null            then '0'
                when e.avaluo_exento = 0                then '0'
                when ef.cod_exencion = pe1.cod_exencion then '1'
                when ef.cod_exencion = pe2.cod_exencion then '2'
                else '0'
           end,
           lpad(cast(coalesce(a.avaluo_terreno, 0) as char), 15, '0'),
           lpad(cast(coalesce(a.avaluo_construccion, 0) as char), 15, '0'),
           pp.moneda_simulacion,
           case when eac.serie = 'A' 
               -- TODO: revisar, tal vez falte actualizar beneficio_casa_patronal por IPC
               then lpad(cast(least(coalesce(pp.beneficio_casa_patronal, 0), coalesce(al.avaluo_construccion_patronal, 0)) as char), 8, '0')
               else ''
           end,
           case when eac.serie = 'N'
               then concat(
                        lpad(cast(coalesce(a.avaluo_global, 0) as char), 15, '0'),
                        coalesce(ps.cod_ubicacion, ' '),
                        case when p.tipo = 'PA' then eac.eac_negocio else '00' end
                    )
               else ''
           end
       )
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  left join av30_param_giro.tramo_tasa t
        on t.id_param = s.id_param_tasa
       and t.cod_comuna is null 
       and t.cod_destino is null
       and t.tasa_ref = 0
  join av30_catastro.predio p 
        on p.id_catastro = s.id_catastro
  left join av30_catastro.predio_exencion pe1
        on pe1.id_catastro = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_catastro = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = s.id_avaluo
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e 
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = s.id_avaluo
       and ef.rol = p.rol
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by p.rol
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''
