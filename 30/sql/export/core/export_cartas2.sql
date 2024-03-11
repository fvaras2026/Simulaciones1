select concat(
           rol,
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
                          then round(coalesce(monto_cuota_vigente, 0) / 2.0) 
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
select prc.rol,
       eac.serie,
       eac.ano as ano_eac,
       pp.beneficio_casa_patronal,
       coalesce(dir.direccion, prc.direccion) as direccion,
       prc.ano_vigencia_desde,
       prc.superficie_terreno,
       prc.superficie_construccion,
       prc.volumen_construccion,
       case when eac.serie = 'A'                                            then 0
            when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then 2 -- propiedad abandonada
            when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then 3 -- pozo lastrero
            when sne.rol is not null                                        then 1 -- SNE
            else                                                                 0 -- no SNE
       end as tipo_sne,
       prc.avaluo as avaluo_vigente,
       -- av30_catastro.cuota esta en moneda actual, por ahora no es necesario IPC, ordenar esto!
       case when can.total >= pp.cuota_vigente_minima * coalesce(ipc_cvm.factor_actualizacion, 1) 
            then can.total 
            else 0 
       end as monto_cuota_vigente, 
       ava.avaluo_terreno,
       case when prc.tipo = 'RI' then avl.avaluo_construccion_patronal
            when prc.tipo = 'RP' then 0
            else                      0
       end as avaluo_construccion_patronal, 
       case when prc.tipo = 'RI' then avl.avaluo_construccion_no_patronal
            when prc.tipo = 'RP' then ava.avaluo_construccion
            else                      0
       end as avaluo_construccion_no_patronal, 
       ava.avaluo_bienes_comunes,
       ava.avaluo, 
       ave.avaluo_exento,
       case when cs1.total >= pp.cuota_vigente_minima * coalesce(ipc_cvm.factor_actualizacion, 1)
            then 1
            else 0
       end as afecto,
       cs1.bam_aplica,
       case when dmn.id_param is null then 0 else 1 end as damnificado,
       coalesce(ipc_vig.factor_actualizacion, 1) as ipc_vig,
       coalesce(ipc_sim.factor_actualizacion, 1) as ipc_sim,
       coalesce(ipc_bcp.factor_actualizacion, 1) as ipc_bcp
  from avaluo30.v_ultima_simulacion sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.tipo in ('RI', 'RP') 
       -- and prc.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and prc.cod_comuna = '01101'
  join av30_proceso.eac eab
        on eab.eac = prc.eac_base 
  join av30_simulacion.predio pre
        on pre.id_proceso = sav.id
       and pre.rol = prc.rol
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol
  left join av30_simulacion.predio_avaluo_lineas avl
        on avl.id_proceso = sav.id
       and avl.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = prc.cod_comuna
  left join av30_catastro.direccion dir
        on dir.rol = prc.rol
  left join av30_general.destino dst
        on dst.codigo = prc.cod_destino
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = prc.rol
  left join av30_catastro.cuota can
        on can.id_proceso = sco.id_catastro
       and can.rol = prc.rol
       and can.num_cuota = 1 -- o 2 pq archivo corresponde a cuota 2? confirmar!
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = sco.id
       and cs1.rol = prc.rol
       and cs1.cuota = 1
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id
       and ave.rol = prc.rol
  left join av30_param_predio.damnificado dmn
        on dmn.id_param = sco.id_param_damnificado
       and dmn.rol = prc.rol
  left join av30_general.cambio_moneda ipc_vig -- cambio moneda desde eac origen a moneda actual
        on ipc_vig.moneda1 = eab.moneda
       and ipc_vig.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_cvm -- cambio moneda cuota vig minima a moneda actual
        on ipc_cvm.moneda1 = pp.moneda_cuota_vigente_minima
       and ipc_cvm.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_bcp -- cambio moneda beneficio casa patronal a moneda actual
        on ipc_bcp.moneda1 = pp.moneda_beneficio_casa_patronal
       and ipc_bcp.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 -- where pre.rol in ('053030033300036', '053030029900029', '053030096500128')
 -- where sco.id = 334
 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa
 union all
-- parte 2: predios hijos
select par.rol,
       eac.serie,
       eac.ano as ano_eac,
       sco.beneficio_casa_patronal,
       coalesce(dir.direccion, prc.direccion) as direccion,
       par.ano_vigencia_desde,
       par.superficie_terreno,
       par.superficie_construccion,
       par.volumen_construccion,
       case when eac.serie = 'A'                                            then 0
            when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then 2 -- propiedad abandonada
            when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then 3 -- pozo lastrero
            when sne.rol is not null                                        then 1 -- SNE
            else                                                                 0 -- no SNE
       end as tipo_sne,
       par.avaluo as avaluo_vigente,
       0 as monto_cuota_vigente,
       ava.avaluo_terreno,
       avl.avaluo_construccion_patronal, 
       avl.avaluo_construccion_no_patronal,
       ava.avaluo_bienes_comunes,
       ava.avaluo, 
       ave.avaluo_exento,
       0 as afecto,
       0 as bam_aplica,
       case when dmn.id_param is null then 0 else 1 end as damnificado,
       coalesce(ipc_vig.factor_actualizacion, 1) as ipc_vig,
       coalesce(ipc_sim.factor_actualizacion, 1) as ipc_sim,
       coalesce(ipc_bcp.factor_actualizacion, 1) as ipc_bcp
  from avaluo30.v_ultima_simulacion sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.tipo = 'RP' 
  join av30_proceso.eac eab
        on eab.eac = prc.eac_base 
  join av30_catastro.predio par
        on par.id_proceso = sco.id_catastro
       and par.tipo = 'PA'
       and par.rol_padre = prc.rol
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = par.rol
  left join av30_simulacion.predio_avaluo_lineas avl
        on avl.id_proceso = sav.id
       and avl.rol = par.rol
  left join av30_catastro.direccion dir
        on dir.rol = prc.rol
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id
       and ave.rol = par.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = prc.cod_comuna
  left join avaluo20.destino dst
        on dst.cod_destino = prc.cod_destino
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = prc.rol
  left join av30_param_predio.damnificado dmn
        on dmn.id_param = sco.id_param_damnificado
       and dmn.rol = prc.rol
  left join av30_general.cambio_moneda ipc_vig -- cambio moneda desde eac origen a moneda actual
        on ipc_vig.moneda1 = eab.moneda
       and ipc_vig.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_bcp -- cambio moneda beneficio casa patronal a moneda actual
        on ipc_bcp.moneda1 = pp.moneda_beneficio_casa_patronal
       and ipc_bcp.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 union all
-- parte 3: bienes comunes
select prc.rol,
       eac.serie,
       eac.ano as ano_eac,
       -- TODO: revisar, falta manejar IPC beneficio_casa_patronal!
       sco.beneficio_casa_patronal,
       coalesce(dir.direccion, prc.direccion) as direccion,
       prc.ano_vigencia_desde,
       prc.superficie_terreno,
       prc.superficie_construccion,
       prc.volumen_construccion,
       case when eac.serie = 'A'                                            then 0
            when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then 2 -- propiedad abandonada
            when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then 3 -- pozo lastrero
            when sne.rol is not null                                        then 1 -- SNE
            else                                                                 0 -- no SNE
       end as tipo_sne,
       prc.avaluo as avaluo_vigente,
       0 as monto_cuota_vigente,
       ava.avaluo_terreno,
       0 as avaluo_construccion_patronal,                          -- TODO: revisar, tal vez habria que ver construccion patronal!
       ava.avaluo_construccion as avaluo_construccion_no_patronal, -- TODO: revisar, tal vez habria que ver construccion no patronal!
       0 as avaluo_bienes_comunes,
       ava.avaluo, 
       ave.avaluo_exento,
       0 as afecto,
       0 as bam_aplica,
       case when dmn.id_param is null then 0 else 1 end as damnificado,
       coalesce(ipc_vig.factor_actualizacion, 1) as ipc_vig,
       coalesce(ipc_sim.factor_actualizacion, 1) as ipc_sim,
       0 as ipc_bcp -- beneficio casa patronal no aplica para bienes comunes
  from avaluo30.v_ultima_simulacion sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.tipo = 'BC' 
  join av30_proceso.eac eab
        on eab.eac = prc.eac_base 
  join av30_simulacion.predio_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = prc.cod_comuna
  left join av30_catastro.direccion dir
        on dir.rol = prc.rol
  left join av30_param_predio.sne sne
        on sne.id_param = sav.id_param_sne
       and sne.rol = prc.rol
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id
       and ave.rol = prc.rol
  left join av30_param_predio.damnificado dmn
        on dmn.id_param = sco.id_param_damnificado
       and dmn.rol = prc.rol
  left join av30_general.cambio_moneda ipc_vig -- cambio moneda desde eac origen a moneda actual
        on ipc_vig.moneda1 = eab.moneda
       and ipc_vig.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
  left join av30_general.cambio_moneda ipc_sim -- cambio moneda desde eac destino a moneda actual
        on ipc_sim.moneda1 = eac.moneda
       and ipc_sim.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
) t
 order by 1
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARE2.txt' 
fields terminated by '|' 
 lines terminated by '\n';
