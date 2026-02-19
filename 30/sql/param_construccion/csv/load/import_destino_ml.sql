truncate table av30_param_construccion.destino_ml;

load data infile '/Users/Shared/destino_ml.csv'
into table av30_param_construccion.destino_ml
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_destino, 
    cod_destino_ml
);
commit;
