select concat(
           lpad(cast(row_number() over (order by prc.rol_actual) as char), 8, '0'),
           coalesce(car.tipo_carta, '00'),
           case when trim(coalesce(prc.propietario, '')) = '' or trim(coalesce(prc.propietario, '')) like '---%---'
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(substr(case when trim(coalesce(prc.direccion_postal, '')) = '' 
                            then coalesce(prc.direccion, '') 
                            else prc.direccion_postal end, 1, 50), 50, ' '),           -- direccion postal,
           rpad(substr(coalesce(cmp.nombre, cmn.nombre, ' '), 1, 25), 25, ' '),
           prc.rol_actual,
           lpad(coalesce(prc.cod_comuna_postal, '0'), 5, '0'),
           rpad(substr(coalesce(prc.direccion, ' '), 1, 40), 40, ' '), -- TODO: falta concatenar poblacion!
           prc.rol_actual,
           rpad(substr(cmn.nombre, 1, 25), 25, ' '),
           rpad(substr(coalesce(dst.nombre, ' '), 1, 32), 32, ' '),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo_terreno, 0)) as char), 15, '0'),
           case when eac.serie = 'A'
                then lpad(cast(round(coalesce(prc.superficie_terreno, 0) * 100) as char), 12, '0')
                else ''
           end,
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo_construccion)) as char), 15, '0'),
           case when eac.serie = 'A'
                then lpad(cast(round(coalesce(prc.superficie_construccion, 0) * 100) as char), 12, '0')
                else ''
           end,
           case when eac.serie = 'A'
                then lpad(cast(least(coalesce(cam.factor_actualizacion, 1) * 
                                     coalesce(avl.avaluo_construccion_patronal, 0), 
                                     coalesce(ipc_bcp.factor_actualizacion, 1) * 
                                     coalesce(pp.beneficio_casa_patronal, 0))
                               as char), 15, '0')
                else ''
           end,
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo_bienes_comunes, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(e.avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) - 
                     round(coalesce(cam.factor_actualizacion, 1) * coalesce(e.avaluo_exento, 0)) 
                as char), 15, '0'),
           lpad(cast(coalesce(round(sag.cuota_semestral / 2.0), 0) as char), 12, '0'),
           lpad(cast(coalesce(round(cs1.total_sin_beneficios / 2.0), 0) as char), 12, '0'),
           -- periodo 1
           case when coalesce(cs1.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano
                then lpad(cast(round(cs1.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs1.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano
                then lpad(cast(round(cs1.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs1.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano
                then lpad(cast(round(cs1.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs1.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano
                then lpad(cast(round(cs1.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 2
           case when coalesce(cs2.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs2.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs2.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs2.total, 0) and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 3
           case when coalesce(cs3.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs3.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs3.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs3.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 4
           case when coalesce(cs4.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs4.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs4.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs4.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 5
           case when coalesce(cs5.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs5.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs5.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs5.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 6
           case when coalesce(cs6.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs6.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs6.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs6.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 7
           case when coalesce(cs7.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs7.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs7.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs7.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 8
           case when coalesce(cs8.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs8.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs8.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when coalesce(cs8.total, 0) > 0 and prc.ano_vigencia_desde < eac.ano and cs1.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           cast(coalesce(tsc.tipo_sne_carta, prc.tipo_sne_carta) as char)
       ) data
  from avaluo30.v_ultima_simulacion sco
  join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac eac
        on eac.eac = sav.eac
  join av30_simulacion.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
       and prc.tipo in ('RI', 'RP')
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = sav.id
       and a.rol = pre.rol
  left join av30_simulacion.predio_avaluo_lineas avl
        on avl.id_proceso = sav.id
       and avl.rol = prc.rol
  join av30_general.comuna cmn
        on cmn.codigo = pre.cod_comuna
  left join av30_simulacion.cuota_sag sag
        on sag.id_proceso = sco.id
       and sag.rol = pre.rol
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = sco.id
       and cs1.rol = pre.rol
       and cs1.cuota = 1
  left join av30_simulacion.cuota_semestral cs2
        on cs2.id_proceso = sco.id
       and cs2.rol = pre.rol
       and cs2.cuota = 2
  left join av30_simulacion.cuota_semestral cs3
        on cs3.id_proceso = sco.id
       and cs3.rol = pre.rol
       and cs3.cuota = 3
  left join av30_simulacion.cuota_semestral cs4
        on cs4.id_proceso = sco.id
       and cs4.rol = pre.rol
       and cs4.cuota = 4
  left join av30_simulacion.cuota_semestral cs5
        on cs5.id_proceso = sco.id
       and cs5.rol = pre.rol
       and cs5.cuota = 5
  left join av30_simulacion.cuota_semestral cs6
        on cs6.id_proceso = sco.id
       and cs6.rol = pre.rol
       and cs6.cuota = 6
  left join av30_simulacion.cuota_semestral cs7
        on cs7.id_proceso = sco.id
       and cs7.rol = pre.rol
       and cs7.cuota = 7
  left join av30_simulacion.cuota_semestral cs8
        on cs8.id_proceso = sco.id
       and cs8.rol = pre.rol
       and cs8.cuota = 8
  left join av30_catastro.cuota ct0
        on ct0.id_proceso = sco.id_catastro
       and ct0.rol = pre.rol
       and ct0.num_cuota = 1
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = sav.id
       and e.rol = pre.rol
  left join av30_general.comuna cmp
        on cmp.codigo = prc.cod_comuna_postal
  left join av30_general.destino dst
        on dst.codigo = prc.cod_destino
  left join av30_simulacion.carta car
        on car.id_proceso = sco.id
       and car.rol = pre.rol
  left join av30_param_predio.tipo_sne_carta tsc
        on tsc.id_param = sco.id_param_tipo_sne_carta
       and tsc.rol = pre.rol
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_bcp -- cambio moneda beneficio casa patronal a moneda actual
        on ipc_bcp.moneda1 = pp.moneda_beneficio_casa_patronal
       and ipc_bcp.moneda2 = pp.moneda_simulacion
 -- where sco.id = 334
 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa
 order by prc.rol_actual
  into outfile 'E:/REAV_SNE_2024/core/cartas_print.txt' 
fields terminated by '|' 
 lines terminated by '\n';
