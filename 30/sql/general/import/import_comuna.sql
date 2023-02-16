truncate table avaluo30.comuna;

load data infile 'import/general/comuna.csv'
into table avaluo30.comuna
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna, 
    nombre_comuna,
    cod_direccion_regional
);
commit;
