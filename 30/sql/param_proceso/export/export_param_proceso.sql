select 'id',
       'nombre',
       'eac',
       'es_simulacion0',
       'usa_datos_catastro',
       'factor_terreno',
       'factor_construccion',
       'ano_proceso',
       'moneda_simulacion',
       'beneficio_casa_patronal',
       'monto_exencion',
       'exencion_plenos_derechos',
       'monto_cambio_tasa',
       'cuota_base_minima',
       'cuota_vigente_minima'
 union all
select *
  from (
select id,
       nombre,
       eac,
       es_simulacion0,
       usa_datos_catastro,
       factor_terreno,
       factor_construccion,
       coalesce(ano_proceso, ''),
       coalesce(moneda_simulacion, ''),
       coalesce(beneficio_casa_patronal, ''),
       coalesce(monto_exencion, ''),
       coalesce(exencion_plenos_derechos, ''),
       coalesce(monto_cambio_tasa, ''),
       coalesce(cuota_base_minima, ''),
       coalesce(cuota_vigente_minima, '')
  from av30_proceso.param_proceso
 order by id) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/param_proceso.csv' 
fields terminated by '|' 
 lines terminated by '\n';
