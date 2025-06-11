truncate table av30_param_terreno.factor_superficie;

load data infile '/Users/Shared/factor_superficie.csv'
into table av30_param_terreno.factor_superficie
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_comuna,
    cod_ah,
    superficie_desde,
    @superficie_hasta,
    factor
) set
    superficie_hasta = nullif(@superficie_hasta, '');
commit;
