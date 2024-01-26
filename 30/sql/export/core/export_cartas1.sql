-- parte 1: predios independientes, predios padres (join contribucion)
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
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) as char), 15, '0'),
           case when cnt.total is null or eac.ano is null or prc.ano_vigencia_desde is null then '00'
                when cnt.total <= 2686 and eac.ano <= prc.ano_vigencia_desde then '03' -- exento, recien incluido
                when cnt.total <= 2686 and 0 < can.total                     then '02' -- exento, anteriormente afecto
                when cnt.total <= 2686                                       then '01' -- exento, anteriormente exento
                when cnt.total >  2686 and eac.ano <= prc.ano_vigencia_desde then '06' -- afecto, recien incluido
                when cnt.total >  2686 and cnt.alza_gradual_aplica = 1       then '05' -- afecto, con alza gradual
                else                                                              '04' -- afecto, sin alza gradual
           end,                  -- num carta
           lpad(cast(coalesce(round(sag.cuota_semestral / 2.0), 0) as char), 13, '0'),
           rpad(case when eac.serie = 'A' then coalesce(tc.nombre2, ' ') else ' ' end, 25, ' '),                             -- tipo camino
           lpad(cast(case when eac.serie = 'A' then coalesce(round(prc.distancia_a_camino), 0) else 0 end as char), 3, '0'), -- distancia a camino
           lpad(cast(round(case when eac.serie = 'A' then coalesce(fc.factor, 1) else 1 end * 100) as char), 4, '0')         -- factor distancia a camino
       ) data
  from avaluo30.v_ultima_simulacion sco
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       -- and prc.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and prc.cod_comuna = '01101'
  join av30_simulacion.predio pre
        on pre.id_proceso = sav.id
       and pre.rol = prc.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = sav.id
       and a.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = pre.cod_comuna
  join av30_simulacion.cuota_semestral cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = prc.rol
       and cnt.cuota = 1
  left join av30_general.destino dst
        on dst.codigo = prc.cod_destino
  left join av30_param_suelo.tipo_camino tc 
        on tc.codigo = prc.tipo_camino 
  left join av30_simulacion.predio_factor fc
        on fc.id_proceso = sco.id_avaluo
       and fc.rol = pre.rol 
       and fc.cod_factor = 'RECAM'
  left join av30_catastro.cuota can
        on can.id_proceso = sco.id_catastro
       and can.rol = prc.rol
       and can.num_cuota = 1
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = sco.id
       and sag.rol = prc.rol
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda_simulacion
 -- where sco.id = 334
 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa
/* 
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
           '07',                 -- num carta
           lpad('0', 13, '0'),
           rpad(case when eac.serie = 'A' then coalesce(tc.nombre2, ' ') else ' ' end, 25, ' '),                             -- tipo camino
           lpad(cast(case when eac.serie = 'A' then coalesce(round(prc.distancia_a_camino), 0) else 0 end as char), 3, '0'), -- distancia a camino
           lpad(cast(round(case when eac.serie = 'A' then coalesce(fc.factor, 1) else 1 end * 100) as char), 4, '0')         -- factor distancia a camino
       ) data
  from avaluo30.v_ultima_simulacion sco
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.tipo = 'RP' 
  join av30_catastro.predio par
        on par.id_proceso = sco.id_catastro
       and par.tipo = 'PA'
       and par.rol_padre = prc.rol
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = par.cod_comuna
  left join av30_general.destino dst
        on dst.codigo = par.cod_destino
  left join av30_param_suelo.tipo_camino tc 
        on tc.codigo = prc.tipo_camino 
  left join av30_simulacion.predio_factor fc
        on fc.id_proceso = sco.id_avaluo
       and fc.rol = prc.rol 
       and fc.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda_simulacion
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
           '07',                 -- num carta
           lpad('0', 13, '0'),
           rpad(case when eac.serie = 'A' then coalesce(tc.nombre2, ' ') else ' ' end, 25, ' '),                             -- tipo camino
           lpad(cast(case when eac.serie = 'A' then coalesce(round(prc.distancia_a_camino), 0) else 0 end as char), 3, '0'), -- distancia a camino
           lpad(cast(round(case when eac.serie = 'A' then coalesce(fc.factor, 1) else 1 end * 100) as char), 4, '0')         -- factor distancia a camino
       ) data
  from avaluo30.v_ultima_simulacion sco
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.tipo = 'BC' 
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = prc.cod_comuna
  left join av30_general.destino dst
        on dst.codigo = prc.cod_destino
  left join av30_param_suelo.tipo_camino tc 
        on tc.codigo = prc.tipo_camino 
  left join av30_simulacion.predio_factor fc
        on fc.id_proceso = sco.id_avaluo
       and fc.rol = prc.rol 
       and fc.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda_simulacion
*/
  order by 1
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARE1.txt' 
  -- into outfile 'export/BRTMPCARE1.txt' 
fields terminated by '|' 
 lines terminated by '\n';
