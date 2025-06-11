truncate table av30_param_terreno.factor_altura;

load data infile '/Users/Shared/factor_altura.csv'
into table av30_param_terreno.factor_altura
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_comuna,
    cod_ah,
    piso_desde,
    @piso_hasta,
    factor
) set
    piso_hasta = nullif(@piso_hasta, '');
commit;
