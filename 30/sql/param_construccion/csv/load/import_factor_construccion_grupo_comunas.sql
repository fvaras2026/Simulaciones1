truncate table av30_param_construccion.grupo_comunal;

load data infile '/Users/Shared/grupo_comunal.csv'
into table av30_param_construccion.grupo_comunal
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
