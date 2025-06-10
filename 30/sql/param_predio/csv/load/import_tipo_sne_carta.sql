truncate table av30_param_predio.tipo_sne_carta;

load data infile '/Users/Shared/tipo_sne_carta.csv'
into table av30_param_predio.tipo_sne_carta
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol,
    tipo_sne_carta
);
commit;
