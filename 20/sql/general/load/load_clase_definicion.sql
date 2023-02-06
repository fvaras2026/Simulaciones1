use avaluo20;

truncate table clase_definicion;

load data infile 'import/data/clases.csv'
into table clase_definicion
character set utf8
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(
    cod_clase,
    descripcion,
    tipo,
    unidad
);

commit;
