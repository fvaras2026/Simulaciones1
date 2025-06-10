truncate table av30_param_predio.sne;

load data infile '/Users/Shared/sne.csv'
into table av30_param_predio.sne
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol
);
commit;
