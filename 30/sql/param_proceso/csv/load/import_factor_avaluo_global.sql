truncate table av30_proceso.factor_avaluo_global;

load data infile '/Users/Shared/factor_avaluo_global.csv'
into table av30_proceso.factor_avaluo_global
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    eac_base,
    factor_avaluo_global
);
commit;
