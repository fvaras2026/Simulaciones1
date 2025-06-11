truncate table av30_param_suelo.factor_distancia_camino_comuna;

load data infile '/Users/Shared/factor_distancia_camino_comuna.csv'
into table av30_param_suelo.factor_distancia_camino_comuna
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
