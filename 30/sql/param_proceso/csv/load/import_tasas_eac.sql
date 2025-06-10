truncate table av30_proceso.tasas_eac;

load data infile '/Users/Shared/tasas_eac.csv'
into table av30_proceso.tasas_eac
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    eac,
    cod_destino,
    avaluo_desde,
    @avaluo_hasta,
    tasa
) set
    avaluo_hasta = nullif(@avaluo_hasta, '');
commit;
