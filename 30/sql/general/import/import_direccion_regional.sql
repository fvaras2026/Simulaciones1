truncate table avaluo30.direccion_regional;

load data infile 'import/general/direcciones_regionales.csv'
into table av30_general.direccion_regional
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo, 
    nombre
);
commit;
