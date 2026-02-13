load data infile 'import/catastro/proceso.csv'
into table avaluo30.proceso
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
       @id,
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
       factor_terreno, 
       factor_construccion, 
       piso_ref, 
       @avaluo_exencion_total,
       tipo_moneda_construccion, 
       -- tipo_moneda_terreno, (en version 2.0 no esta en el export)
       monto_uf, 
       @semestre_moneda, 
       moneda_simulacion, 
       procesa_solo_setup, 
       procesa_solo_sne, 
       usa_datos_catastro, 
       usa_parametros_terreno, 
       calcula_avaluo_exento_habitacional, 
       -- calcula_factor_frente_fondo, 
       calcula_contribuciones, 
       @calcula_cuota_comparacion, 
       @ano_depreciacion
) set avaluo_exencion_total = nullif(trim(@avaluo_exencion_total), ''),
      ano_depreciacion = nullif(trim(@ano_depreciacion), ''),
      moneda_terreno = @semestre_moneda,
      moneda_construccion = @semestre_moneda;

commit;
