truncate table av30_param_suelo.factor_distancia_camino;

load data infile '/Users/Shared/factor_distancia_camino.csv'
into table av30_param_suelo.factor_distancia_camino
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_grupo_comunas,
    tipo_camino,
    distancia_desde,
    @distancia_hasta,
    porcentaje_rebaja
) set
    distancia_hasta = nullif(@distancia_hasta, '');
commit;
