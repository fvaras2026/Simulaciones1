truncate table av30_general.rol_cambio_comuna;

load data infile '/Users/Shared/rol_cambio_comuna.csv'
into table av30_general.rol_cambio_comuna
character set utf8
fields terminated by '|'
lines terminated by '\n'
ignore 1 rows
(
    rol_cnp,
    cod_comuna_cnp,
    manzana_cnp,
    num_predio_cnp,
    rol_actual,
    cod_comuna_actual,
    manzana_actual,
    num_predio_actual
);
commit;
