truncate table av30_param_giro.tasas;

load data infile '/Users/Shared/tasas.csv'
into table av30_param_giro.tasas
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_destino,
    avaluo_desde,
    @avaluo_hasta,
    tasa
) set
    avaluo_hasta = nullif(@avaluo_hasta, '');
commit;
