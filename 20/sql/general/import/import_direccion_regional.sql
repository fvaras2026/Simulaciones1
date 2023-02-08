truncate table avaluo20.direccion_regional;

load data infile 'import/general/direccion_regional.csv'
into table avaluo20.direccion_regional
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_direccion_regional, 
    nombre_direccion_regional,
    orden
);
commit;
