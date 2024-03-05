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
  from avaluo30.v_ultima_simulacion sco
  left join av30_proceso.param_proceso pp 
        on pp.id = sco.id_param_proceso
  join av30_proceso.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_avaluo, sco.id)
  join av30_proceso.eac 
        on eac.eac = sav.eac
  join av30_catastro.linea lin
        on lin.id_proceso = sav.id_catastro
       and lin.tipo_construccion = 1
       -- para filtrar por comuna
       -- and lin.cod_comuna = '01101'
  left join av30_general.clase_definicion cld
        on cld.cod_clase = lin.cod_clase
  left join av30_simulacion.linea_construccion lic
        on lic.id_proceso = sav.id
       and lic.rol = lin.rol
       and lic.num_linea = lin.num_linea
  left join av30_simulacion.linea_avaluo ava
        on ava.id_proceso = sav.id
       and ava.rol = lin.rol
       and ava.tipo = lin.tipo
       and ava.num_linea = lin.num_linea
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = coalesce(pp.moneda_simulacion, sav.moneda_simulacion)
 order by lin.rol,
       lin.num_linea
 -- where sco.id = 334
  -- into outfile 'E:/Reavaluo_SNE_2023/BRTMPCARLC.txt' 
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARLC.txt' 
fields terminated by '|' 
 lines terminated by '\n';
