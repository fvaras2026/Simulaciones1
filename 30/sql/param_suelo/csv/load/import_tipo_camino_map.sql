truncate table av30_param_suelo.tipo_camino_map;

load data infile '/Users/Shared/tipo_camino_map.csv'
into table av30_param_suelo.tipo_camino_map
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo1,
    codigo2
);
commit;
