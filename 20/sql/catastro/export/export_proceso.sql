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
select c.id,
       c.simulacion, 
       c.eac, 
       c.origen, 
       c.tipo, 
       c.tipo_simulacion, 
       c.es_final, 
       c.descripcion, 
       c.fecha_creacion, 
       c.fecha_proceso, 
       c.cuota_base_minima, 
       c.factor_linea_terreno, 
       c.factor_linea_construccion, 
       c.piso_ref, 
       coalesce(c.avaluo_no_agricola_exencion_total, '') as avaluo_no_agricola_exencion_total,
       c.moneda_construccion, 
       c.uf, 
       c.semestre_uf, 
       c.moneda, 
       c.procesa_solo_setup, 
       c.procesa_solo_sne, 
       c.usa_datos_catastro, 
       c.usa_parametros_terreno, 
       c.calcula_avaluo_exento_habitacional, 
       c.calcula_factor_frente_fondo, 
       c.calcula_contribuciones, 
       c.calcula_cuota_comparacion, 
       coalesce(c.ano_depreciacion, '') as ano_depreciacion
  from avaluo20.v_ultima_simulacion s
  join avaluo20.proceso c on c.id = s.id_catastro
 order by s.id) t

  into outfile 'export/catastro/proceso.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
 
