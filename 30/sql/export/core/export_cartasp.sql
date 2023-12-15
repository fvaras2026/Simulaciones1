select concat(
           lpad(cast(row_number() over (order by pre.rol_actual) as char), 8, '0'),
           case when cnt.es_afecto is null or eac.ano is null or pre.ano_vigencia_desde is null then '00'
                when cnt.es_afecto = 0 and eac.ano <= pre.ano_vigencia_desde then '03' -- exento, recien incluido
                when cnt.es_afecto = 0 and 0 < cnt.cuota_anterior            then '02' -- exento, anteriormente afecto
                when cnt.es_afecto = 0                                       then '01' -- exento, anteriormente exento
                when cnt.es_afecto = 1 and eac.ano <= pre.ano_vigencia_desde then '06' -- afecto, recien incluido
                when cnt.es_afecto = 1 and cnt.alza_gradual1_aplica = 1      then '05' -- afecto, con alza gradual
                else                                                              '04' -- afecto, sin alza gradual
           end, -- num carta
           case when trim(coalesce(prc.propietario, '')) = '' or trim(prc.propietario) like '---%---'
               then rpad('NO REGISTRADO', 40, ' ')
               else rpad(substr(coalesce(prc.propietario, ' '), 1, 40), 40, ' ')
           end,
           
           rpad(substr(case when trim(coalesce(prc.direccion_postal, '')) = '' 
                            then coalesce(prc.direccion, '') 
                            else prc.direccion_postal end, 1, 50), 50, ' '),           -- direccion postal,
           rpad(substr(coalesce(cmp.nombre_comuna, cmn.nombre_comuna, ' '), 1, 25), 25, ' '),
           pre.rol_actual,
           coalesce(prc.cod_comuna_postal, '00000'),
           rpad(substr(coalesce(prc.direccion, ' '), 1, 40), 40, ' '), -- TODO: falta concatenar poblacion!
           pre.rol_actual,
           rpad(substr(cmn.nombre_comuna, 1, 25), 25, ' '),
           rpad(substr(coalesce(dst.descripcion, ' '), 1, 32), 32, ' '),
           
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_bienes_comunes, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_total, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_total, 0)) - 
                     round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_exento, 0)) 
                as char), 15, '0'),
           lpad(cast(coalesce(round(cnt.cuota_sin_alza_gradual / 2.0), 0) as char), 12, '0'),
           lpad(cast(round(cnt.cuota1_sin_alza_gradual / 2.0) as char), 12, '0'), 

           -- periodo 1
           lpad(cast(round(cnt.cuota_neta1 / 2.0) as char), 12, '0'), 
           lpad(cast(round(cnt.cuota_adicional1 / 2.0) as char), 12, '0'), 
           lpad(cast(round(cnt.cuota_sobretasa1 / 2.0) as char), 12, '0'), 
           lpad(cast(round(cnt.cuota1 / 2.0) as char), 12, '0'), 
           
           -- periodo 2
           case when cnt.es_afecto = 1 
                 and pre.ano_vigencia_desde < eac.ano
                 and cnt.alza_gradual1_aplica = 1
                then lpad(cast(round(cnt.cuota_neta2 / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cnt.es_afecto = 1 
                 and pre.ano_vigencia_desde < eac.ano
                 and cnt.alza_gradual1_aplica = 1
                then lpad(cast(round(cnt.cuota_adicional2 / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cnt.es_afecto = 1 
                 and pre.ano_vigencia_desde < eac.ano
                 and cnt.alza_gradual1_aplica = 1
                then lpad(cast(round(cnt.cuota_sobretasa2 / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           case when cnt.es_afecto = 1 
                 and pre.ano_vigencia_desde < eac.ano
                 and cnt.alza_gradual1_aplica = 1
                then lpad(cast(round(cnt.cuota2 / 2.0) as char), 12, '0')
                else lpad('0', 12, '0')
           end, 
           
           -- periodo 3
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           
           -- periodo 4
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           
           -- periodo 5
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           
           -- periodo 6
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           
           -- periodo 7
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           
           -- periodo 8
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 
           lpad('0', 12, '0'), 

           case when pre.tipo_sne = 'PA' then '2' -- propiedad abandonada
                when pre.tipo_sne = 'PL' then '3' -- pozo lastrero
                else                          '1' -- SNE
           end 
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano

       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'

  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = pre.cod_comuna
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol

  left join avaluo20.comuna cmp
        on cmp.cod_comuna = prc.cod_comuna_postal
  left join avaluo20.destino dst
        on dst.cod_destino = pre.cod_destino
  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda

 -- where sco.id = 334
 
 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa
 
 order by pre.rol_actual

  into outfile 'export/cartas_print.txt' 
fields terminated by ';' 
 lines terminated by '\n';
