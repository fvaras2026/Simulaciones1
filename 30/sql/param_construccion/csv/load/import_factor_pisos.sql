load data infile '/Users/Shared/factor_pisos.csv'
into table av30_param_construccion.factor_pisos
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase,
    calidad,
    piso_desde,
    @piso_hasta,
    factor
) set
    id_param = ?,
    piso_hasta = nullif(@piso_hasta, '');
