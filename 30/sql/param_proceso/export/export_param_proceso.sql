select 'id',
       'nombre',
       'eac',
       'es_simulacion0',
       'usa_datos_catastro',
       'factor_terreno',
       'factor_construccion',
       'calcula_factor_frente_fondo',
       'ano_proceso',
       'moneda_simulacion',
       'beneficio_casa_patronal',
       'moneda_beneficio_casa_patronal',
       'monto_exencion',
       'moneda_monto_exencion',
       'exencion_plenos_derechos',
       'moneda_exencion_plenos_derechos',
       'monto_cambio_tasa',
       'moneda_monto_cambio_tasa',
       'cuota_base_minima',
       'moneda_cuota_base_minima',
       'cuota_vigente_minima',
       'moneda_cuota_vigente_minima'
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
       calcula_factor_frente_fondo,
       coalesce(ano_proceso, ''),
       coalesce(moneda_simulacion, ''),
       coalesce(beneficio_casa_patronal, ''),
       coalesce(moneda_beneficio_casa_patronal, ''),
       coalesce(monto_exencion, ''),
       coalesce(moneda_monto_exencion, ''),
       coalesce(exencion_plenos_derechos, ''),
       coalesce(moneda_exencion_plenos_derechos, ''),
       coalesce(monto_cambio_tasa, ''),
       coalesce(moneda_monto_cambio_tasa, ''),
       coalesce(cuota_base_minima, ''),
       coalesce(moneda_cuota_base_minima, ''),
       coalesce(cuota_vigente_minima, ''),
       coalesce(moneda_cuota_vigente_minima, '')
  from av30_proceso.param_proceso
 order by id) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/param_proceso.csv' 
fields terminated by '|' 
 lines terminated by '\n';

-- ojo, faltan al menos las siguientes columnas:
-- - usa_condicion_especial_construccion
-- - usa_factor_altura
-- - usa_factor_guia_terreno
