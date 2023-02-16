select 'id_simulacion',
       'id_simulacion_avaluo',
       'simulacion',
       'simulacion_avaluo',
       'activo',
       'tasa_menor',
       'tasa_mayor',
       'factor_ajuste_terreno',
       'factor_ajuste_construccion',
       'exencion_habitacional',
       'monto_cambio_tasa'
 union all
select id_simulacion,
       id_simulacion_avaluo,
       simulacion,
       simulacion_avaluo,
       1 as activo,
       coalesce(tasa_menor, ''),
       coalesce(tasa_mayor, ''),
       coalesce(factor_ajuste_terreno, ''),
       coalesce(factor_ajuste_construccion, ''),
       coalesce(exencion_habitacional, ''),
       coalesce(monto_cambio_tasa, '')
  from sal_simulacion
  into outfile 'export/simulaciones.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';

select 'id_simulacion',
       'simulacion',
       'eac_origen',
       'factor'
 union all
select id_simulacion,
       simulacion,
       coalesce(eac_origen, ''),
       coalesce(factor, '')
  from sal_factor_avaluo_global
  into outfile 'export/fag.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
