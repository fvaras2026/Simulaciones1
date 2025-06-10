truncate table av30_proceso.param_compuesto;

load data infile '/Users/Shared/param_compuesto.csv'
into table av30_proceso.param_compuesto
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id,
    nombre,
    fecha_creacion,
    eac,
    @id_ref,
    activo,
    descripcion,
    @tipo_moneda_montos,
    @moneda_montos
) set
    id_ref = nullif(@id_ref, ''),
    tipo_moneda_montos = nullif(@tipo_moneda_montos, ''),
    moneda_montos = nullif(@moneda_montos, '');
commit;
