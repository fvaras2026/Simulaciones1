truncate table av30_proceso.param_proceso;

load data infile '/Users/Shared/param_proceso.csv'
into table av30_proceso.param_proceso
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id,
    nombre,
    eac,
    es_simulacion0,
    usa_datos_catastro,
    factor_terreno,
    factor_construccion,
    calcula_factor_frente_fondo,
    @ano_proceso,
    moneda_simulacion,
    @beneficio_casa_patronal,
    @moneda_beneficio_casa_patronal,
    @monto_exencion,
    @moneda_monto_exencion,
    @exencion_plenos_derechos,
    @moneda_exencion_plenos_derechos,
    @monto_cambio_tasa,
    @moneda_monto_cambio_tasa,
    cuota_base_minima,
    moneda_cuota_base_minima,
    cuota_vigente_minima,
    moneda_cuota_vigente_minima
) set
    ano_proceso = nullif(@ano_proceso, ''),
    beneficio_casa_patronal = nullif(@beneficio_casa_patronal, ''),
    moneda_beneficio_casa_patronal = nullif(@moneda_beneficio_casa_patronal, ''),
    monto_exencion = nullif(@monto_exencion, ''),
    moneda_monto_exencion = nullif(@moneda_monto_exencion, ''),
    exencion_plenos_derechos = nullif(@exencion_plenos_derechos, ''),
    moneda_exencion_plenos_derechos = nullif(@moneda_exencion_plenos_derechos, ''),
    monto_cambio_tasa = nullif(@monto_cambio_tasa, ''),
    moneda_monto_cambio_tasa = nullif(@moneda_monto_cambio_tasa, '');
commit;

-- ojo, faltan al menos las siguientes columnas:
-- - usa_condicion_especial_construccion
-- - usa_factor_altura
-- - usa_factor_guia_terreno
