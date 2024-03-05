select concat(
           lpad(cast(row_number() over (order by prc.rol_actual) as char), 8, '0'),
           case when cs1.rol is null or eac.ano is null or prc.ano_vigencia_desde is null then '00'
                when cs1.total = 0 and eac.ano <= prc.ano_vigencia_desde then '03' -- exento, recien incluido
                when cs1.total = 0 and 0 < ct0.total                     then '02' -- exento, anteriormente afecto
                when cs1.total = 0                                       then '01' -- exento, anteriormente exento
                when cs1.total = 1 and eac.ano <= prc.ano_vigencia_desde then '06' -- afecto, recien incluido
                when cs1.total = 1 and cs1.alza_gradual_aplica = 1       then '05' -- afecto, con alza gradual
                else                                                              '04' -- afecto, sin alza gradual
           end, -- num carta
           case when trim(coalesce(prc.propietario, '')) = '' or trim(prc.propietario) like '---%---'
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           rpad(substr(case when trim(coalesce(prc.direccion_postal, '')) = '' 
                            then coalesce(prc.direccion, '') 
                            else prc.direccion_postal end, 1, 50), 50, ' '),           -- direccion postal,
           rpad(substr(coalesce(cmp.nombre, cmn.nombre, ' '), 1, 25), 25, ' '),
           prc.rol_actual,
           coalesce(prc.cod_comuna_postal, '00000'),
           rpad(substr(coalesce(prc.direccion, ' '), 1, 40), 40, ' '), -- TODO: falta concatenar poblacion!
           prc.rol_actual,
           rpad(substr(cmn.nombre, 1, 25), 25, ' '),
           rpad(substr(coalesce(dst.nombre, ' '), 1, 32), 32, ' '),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo_terreno, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo_construccion)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo_bienes_comunes, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(e.avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) - 
                     round(coalesce(cam.factor_actualizacion, 1) * coalesce(e.avaluo_exento, 0)) 
                as char), 15, '0'),
           lpad(cast(coalesce(round(sag.cuota_semestral / 2.0), 0) as char), 12, '0'),
           lpad(cast(coalesce(round(sag.cuota_semestral / 2.0), 0) as char), 12, '0'), -- TODO: revisar, no se por que se repite
           -- periodo 1
           lpad(cast(round(cs1.neta / 2.0) as char), 12, '0'), 
           lpad(cast(round(cs1.adicional / 2.0) as char), 12, '0'), 
           lpad(cast(round(cs1.sobretasa / 2.0) as char), 12, '0'), 
           lpad(cast(round(cs1.total / 2.0) as char), 12, '0'), 
           -- periodo 2
           case when cs2.total > 0 and prc.ano_vigencia_desde < eac.ano and cs2.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs2.total > 0 and prc.ano_vigencia_desde < eac.ano and cs2.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs2.total > 0 and prc.ano_vigencia_desde < eac.ano and cs2.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs2.total > 0 and prc.ano_vigencia_desde < eac.ano and cs2.alza_gradual_aplica = 1
                then lpad(cast(round(cs2.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 3
           case when cs3.total > 0 and prc.ano_vigencia_desde < eac.ano and cs3.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs3.total > 0 and prc.ano_vigencia_desde < eac.ano and cs3.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs3.total > 0 and prc.ano_vigencia_desde < eac.ano and cs3.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs3.total > 0 and prc.ano_vigencia_desde < eac.ano and cs3.alza_gradual_aplica = 1
                then lpad(cast(round(cs3.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 4
           case when cs4.total > 0 and prc.ano_vigencia_desde < eac.ano and cs4.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs4.total > 0 and prc.ano_vigencia_desde < eac.ano and cs4.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs4.total > 0 and prc.ano_vigencia_desde < eac.ano and cs4.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs4.total > 0 and prc.ano_vigencia_desde < eac.ano and cs4.alza_gradual_aplica = 1
                then lpad(cast(round(cs4.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 5
           case when cs5.total > 0 and prc.ano_vigencia_desde < eac.ano and cs5.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs5.total > 0 and prc.ano_vigencia_desde < eac.ano and cs5.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs5.total > 0 and prc.ano_vigencia_desde < eac.ano and cs5.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs5.total > 0 and prc.ano_vigencia_desde < eac.ano and cs5.alza_gradual_aplica = 1
                then lpad(cast(round(cs5.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 6
           case when cs6.total > 0 and prc.ano_vigencia_desde < eac.ano and cs6.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs6.total > 0 and prc.ano_vigencia_desde < eac.ano and cs6.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs6.total > 0 and prc.ano_vigencia_desde < eac.ano and cs6.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs6.total > 0 and prc.ano_vigencia_desde < eac.ano and cs6.alza_gradual_aplica = 1
                then lpad(cast(round(cs6.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 7
           case when cs7.total > 0 and prc.ano_vigencia_desde < eac.ano and cs7.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs7.total > 0 and prc.ano_vigencia_desde < eac.ano and cs7.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs7.total > 0 and prc.ano_vigencia_desde < eac.ano and cs7.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs7.total > 0 and prc.ano_vigencia_desde < eac.ano and cs7.alza_gradual_aplica = 1
                then lpad(cast(round(cs7.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           -- periodo 8
           case when cs8.total > 0 and prc.ano_vigencia_desde < eac.ano and cs8.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.neta / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs8.total > 0 and prc.ano_vigencia_desde < eac.ano and cs8.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.adicional / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs8.total > 0 and prc.ano_vigencia_desde < eac.ano and cs8.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.sobretasa / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cs8.total > 0 and prc.ano_vigencia_desde < eac.ano and cs8.alza_gradual_aplica = 1
                then lpad(cast(round(cs8.total / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when prc.tipo_sne = 'PA' then '2' -- propiedad abandonada
                when prc.tipo_sne = 'PL' then '3' -- pozo lastrero
                else                          '1' -- SNE
           end 
       ) data
  from avaluo30.v_ultima_simulacion sco
  left join av30_proceso.param_proceso pp
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_simulacion.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'
  join av30_catastro.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = sav.id
       and a.rol = pre.rol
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
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 -- where sco.id = 334
 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa
 order by prc.rol_actual
  into outfile 'E:/REAV_SNE_2024/core/cartas_print.txt' 
fields terminated by '|' 
 lines terminated by '\n';
