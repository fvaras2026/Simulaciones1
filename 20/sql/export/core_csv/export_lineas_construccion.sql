select 'comuna_predio_cnp',
       'manzana_predio_cnp',
       'num_predio_cnp',
       'tipo_linea',
       'num_linea',
       'clase',
       'calidad',
       'condicion_especial',
       'ano_construccion',
       'destino',
       'superficie',
       'volumen',
       'coef_condicion_especial',
       'coef_depreciacion',
       'avaluo',
       'num_pisos',
       'otro',
       'coef_guia_comercial',
       'coef_corrector_comercial'

 union all

select * from (

select 
           lin.cod_comuna_cnp,
           lin.manzana_cnp,
           lin.num_predio_cnp,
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
           lpad(cast(round(100 * coalesce(lin.factor_condicion, 1)) as char), 5, '0'),
           lpad(cast(round(1000 * coalesce(lin.factor_depreciacion, 1)) as char), 6, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(lin.avaluo, 0)) as char), 15, '0'),
           lpad(cast(coalesce(lin.numero_piso, 0) as char), 3, '0'),
           lpad(cast(round(100 * coalesce(lin.factor_otros, 1)) as char), 4, '0'),
           lpad(cast(round(100 * coalesce(lin.factor_guia_comercial, 1)) as char), 4, '0'),
           lpad(cast(round(100 * coalesce(lin.factor_corrector_comercial, 1)) as char), 4, '0')
       
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.linea lin
        on lin.id_proceso = sav.id
       and lin.tipo_construccion = 1

       -- para filtrar por comuna
       -- and lin.cod_comuna = '01101'

  left join avaluo20.clase_definicion cld
        on cld.cod_clase = lin.cod_clase
  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda
 -- where sco.id = 334
 order by lin.rol,
       lin.num_linea

) t

  into outfile 'export/BRTMPCARLC.csv' 
fields terminated by '|'
 lines terminated by '\n';
