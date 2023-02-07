select 'id',
       'simulacion', 
       'eac', 
       'origen', 
       'tipo', 
       'tipo_simulacion', 
       'es_final', 
       'descripcion', 
       'fecha_creacion', 
       'fecha_proceso', 
       'cuota_base_minima', 
       'factor_linea_terreno', 
       'factor_linea_construccion', 
       'piso_ref', 
       'avaluo_no_agricola_exencion_total',
       'moneda_construccion', 
       'uf', 
       'semestre_uf', 
       'moneda', 
       'procesa_solo_setup', 
       'procesa_solo_sne', 
       'usa_datos_catastro', 
       'usa_parametros_terreno', 
       'calcula_avaluo_exento_habitacional', 
       'calcula_factor_frente_fondo', 
       'calcula_contribuciones', 
       'calcula_cuota_comparacion', 
       'ano_depreciacion'

union all

select * 
  from (
select id,
       simulacion, 
       eac, 
       origen, 
       tipo, 
       tipo_simulacion, 
       es_final, 
       descripcion, 
       fecha_creacion, 
       fecha_proceso, 
       cuota_base_minima, 
       factor_linea_terreno, 
       factor_linea_construccion, 
       piso_ref, 
       coalesce(avaluo_no_agricola_exencion_total, '') as avaluo_no_agricola_exencion_total,
       moneda_construccion, 
       uf, 
       semestre_uf, 
       moneda, 
       procesa_solo_setup, 
       procesa_solo_sne, 
       usa_datos_catastro, 
       usa_parametros_terreno, 
       calcula_avaluo_exento_habitacional, 
       calcula_factor_frente_fondo, 
       calcula_contribuciones, 
       calcula_cuota_comparacion, 
       coalesce(ano_depreciacion, '') as ano_depreciacion
  from avaluo20.v_ultima_simulacion s
 order by s.id) t

  into outfile 'export/catastro/proceso.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
 
