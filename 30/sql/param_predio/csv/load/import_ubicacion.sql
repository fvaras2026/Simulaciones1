truncate table av30_param_predio.ubicacion;

load data infile '/Users/Shared/ubicacion.csv'
into table av30_param_predio.ubicacion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol,
    cod_ubicacion
);
commit;
