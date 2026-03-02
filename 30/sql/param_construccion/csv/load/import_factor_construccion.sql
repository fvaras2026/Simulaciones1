truncate table av30_param_construccion.factor_grupo_comunal;

load data infile '/Users/Shared/factor_grupo_comunal.csv'
into table av30_param_construccion.factor_grupo_comunal
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_grupo_comunas,
    factor
);
commit;
