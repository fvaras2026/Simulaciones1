truncate table av30_param_construccion.clase_construccion_ml;

load data infile '/Users/Shared/clase_construccion_ml.csv'
into table av30_param_construccion.clase_construccion_ml
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase, 
    cod_clase_ml
);
commit;
