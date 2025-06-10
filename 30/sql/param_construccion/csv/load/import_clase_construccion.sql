truncate table av30_param_construccion.clase_construccion;

load data infile '/Users/Shared/clase_construccion.csv'
into table av30_param_construccion.clase_construccion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase, 
    descripcion
);
commit;
