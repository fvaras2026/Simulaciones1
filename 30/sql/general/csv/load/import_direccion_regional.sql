truncate table av30_general.direccion_regional;

load data infile '/Users/Shared/direccion_regional.csv'
into table av30_general.direccion_regional
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo, 
    nombre
);
commit;
