truncate table av30_param_construccion.zona_ml;

load data infile '/Users/Shared/zona_ml.csv'
into table av30_param_construccion.zona_ml
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_direccion_regional, 
    cod_comuna,
    cod_zona_ml
);
commit;
