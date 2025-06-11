truncate table av30_param_suelo.clase_suelo;

load data infile '/Users/Shared/clase_suelo.csv'
into table av30_param_suelo.clase_suelo
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo,
    nombre
);
commit;
