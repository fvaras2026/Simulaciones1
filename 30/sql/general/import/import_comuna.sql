truncate table avaluo30.comuna;

load data infile 'import/general/comunas.csv'
into table av30_general.comuna
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo, 
    nombre,
    cod_direccion_regional
);
commit;
