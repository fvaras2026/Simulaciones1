load data infile '/Users/Shared/exencion.csv'
into table av30_param_predio.exencion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo,
    tipo,
    @nombre,
    factor,
    exencion_dfl2
)
set id_param=?,
    nombre = nullif(trim(@nombre), '');
