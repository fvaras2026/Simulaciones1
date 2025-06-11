truncate table av30_param_suelo.valor_suelo;

load data infile '/Users/Shared/valor_suelo.csv'
into table av30_param_suelo.valor_suelo
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    cod_comuna,
    sector,
    clase,
    valor
);
commit;
