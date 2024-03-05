-- parte 1: predios independientes, predios padres
select concat(
           prc.rol,
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ava.avaluo_terreno, 0)) as char), 15, '0'),
           -- lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ava.avaluo_construccion, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * (coalesce(avl.avaluo_construccion_patronal, 0) + coalesce(avl.avaluo_construccion_no_patronal, 0))) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * 
                           case when eac.serie = 'A'
                               -- TODO: revisar, tal vez falte actualizar beneficio_casa_patronal por IPC!
                               then least(coalesce(avl.avaluo_construccion_patronal, 0), coalesce(pp.beneficio_casa_patronal, sco.beneficio_casa_patronal, 0))
                               else coalesce(ava.avaluo_bienes_comunes, 0)
                           end
                          ) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ave.avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * (coalesce(ava.avaluo, 0) - coalesce(ave.avaluo_exento, 0))) as char), 15, '0'),
           lpad(cast(round(100 * coalesce(prc.superficie_terreno, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(prc.superficie_construccion, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(prc.volumen_construccion, 0)) as char), 12, '0'),
           rpad(substr(coalesce(dir.direccion, prc.direccion, ' '), 1, 40), 40, ' '),
           lpad(cast(round(coalesce(ipc_vig.factor_actualizacion, 1) *
                           -- case when pre.es_futuro = 0 then prc.avaluo else 0 end) as char), 15, '0'),
                           case when prc.ano_vigencia_desde <= eac.ano then prc.avaluo else 0 end) as char), 15, '0'),
           lpad(cast(round(greatest(coalesce(can.total, 0), 0) / 2.0) as char), 13, '0'), -- TODO: confirmar y generalizar!
           case when dmn.id_param is null then
               case when cs1.rol is not null and cs1.bam_aplica = 1                 then '4' -- BAM
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then '2' -- propiedad abandonada
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then '3' -- pozo lastrero
                    when sne.rol is not null                                        then '1' -- SNE
                    else                                                                 '0' -- no SNE
               end
           else
               case when cs1.rol is not null and cs1.bam_aplica = 1                 then '4' -- BAM
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then '7' -- propiedad abandonada
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then '8' -- pozo lastrero
                    when sne.rol is not null                                        then '6' -- SNE
                    else                                                                 '1' -- no SNE (para serie agricola)
               end 
           end
       ) data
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
 -- where pre.rol in ('053030033300036', '053030029900029', '053030096500128')
 -- where sco.id = 334
 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa
 union all
-- parte 2: predios hijos
select concat(
           par.rol,
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ava.avaluo_terreno, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ava.avaluo_construccion, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ava.avaluo_bienes_comunes, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ave.avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * (coalesce(ava.avaluo, 0) - coalesce(ave.avaluo_exento, 0))) as char), 15, '0'),
           lpad(cast(round(100 * coalesce(par.superficie_terreno, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(par.superficie_construccion, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(par.volumen_construccion, 0)) as char), 12, '0'),
           rpad(substr(coalesce(dir.direccion, prc.direccion, ' '), 1, 40), 40, ' '),
           lpad(cast(round(coalesce(ipc_vig.factor_actualizacion, 1) *
                           -- case when pre.es_futuro = 0 then par.avaluo else 0 end) as char), 15, '0'),
                           case when par.ano_vigencia_desde <= eac.ano then par.avaluo else 0 end) as char), 15, '0'),
           lpad('0', 13, '0'), -- cuota 2 vigente
           case when dmn.id_param is null then
               case when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then '2' -- propiedad abandonada
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then '3' -- pozo lastrero
                    when sne.rol is not null                                        then '1' -- SNE
                    else                                                                 '0' -- no SNE
               end
           else 
               case when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then '7' -- propiedad abandonada
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then '8' -- pozo lastrero
                    when sne.rol is not null                                        then '6' -- SNE
                    else                                                                 '1' -- no SNE (para serie agricola)
               end
           end
       ) data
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
       and ava.rol = prc.rol
  left join av30_catastro.direccion dir
        on dir.rol = prc.rol
  left join av30_simulacion.predio_avaluo_exento ave
        on ave.id_proceso = sav.id
       and ave.rol = prc.rol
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
 union all
-- parte 3: bienes comunes
select concat(
           prc.rol,
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ava.avaluo_terreno, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ava.avaluo_construccion, 0)) as char), 15, '0'),
           lpad('0', 15, '0'), -- avaluo bienes comunes
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * coalesce(ave.avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(ipc_sim.factor_actualizacion, 1) * (coalesce(ava.avaluo, 0) - coalesce(ave.avaluo_exento, 0))) as char), 15, '0'),
           lpad(cast(round(100 * coalesce(prc.superficie_terreno, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(prc.superficie_construccion, 0)) as char), 12, '0'),
           lpad(cast(round(100 * coalesce(prc.volumen_construccion, 0)) as char), 12, '0'),
           rpad(substr(coalesce(dir.direccion, prc.direccion, ' '), 1, 40), 40, ' '),
           lpad(cast(round(coalesce(ipc_vig.factor_actualizacion, 1) * coalesce(prc.avaluo, 0)) as char), 15, '0'),
           lpad('0', 13, '0'), -- cuota 2 vigente
           case when dmn.id_param is null then
               case when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then '2' -- propiedad abandonada
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then '3' -- pozo lastrero
                    when sne.rol is not null                                        then '1' -- SNE
                    else                                                                 '0' -- no SNE
               end 
           else 
               case when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PA' then '7' -- propiedad abandonada
                    when sne.rol is not null and coalesce(prc.tipo_sne, '_') = 'PL' then '8' -- pozo lastrero
                    when sne.rol is not null                                        then '6' -- SNE
                    else                                                                 '1' -- no SNE (para serie agricola)
               end 
           end
       ) data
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
 order by 1
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARE2.txt' 
fields terminated by '|' 
 lines terminated by '\n';
