truncate table av30_param_terreno.valor_terreno;

load data infile '/Users/Shared/valor_terreno.csv'
into table av30_param_terreno.valor_terreno
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_comuna,
    cod_ah,
    valor
);
commit;
