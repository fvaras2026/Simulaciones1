truncate table av30_param_construccion.factor_depreciacion;

load data infile '/Users/Shared/factor_depreciacion.csv'
into table av30_param_construccion.factor_depreciacion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_clase,
    depreciacion,
    max_depreciacion
);
commit;
