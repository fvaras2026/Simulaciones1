truncate table av30_param_suelo.tipo_camino;

load data infile '/Users/Shared/tipo_camino.csv'
into table av30_param_suelo.tipo_camino
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo,
    nombre,
    nombre2
);
commit;
