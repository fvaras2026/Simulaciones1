truncate table av30_param_construccion.valor_construccion;

load data infile '/Users/Shared/valor_construccion.csv'
into table av30_param_construccion.valor_construccion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_clase,
    calidad,
    valor
);
commit;
