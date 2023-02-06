use avaluo20;

truncate table rol_cambio_comuna;

load data infile 'import/data/roles_cambio_comuna.csv'
into table rol_cambio_comuna
character set utf8
fields terminated by ';'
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

insert into log(texto) values('load_rol_cnp.sql: load into rol_cambio_comuna realizado');
commit;
