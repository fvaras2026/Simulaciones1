truncate table av30_param_construccion.factor_construccion_grupo_comunas;

load data infile '/Users/Shared/factor_construccion_grupo_comunas.csv'
into table av30_param_construccion.factor_construccion_grupo_comunas
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_comuna,
    cod_grupo_comunas
);
commit;
