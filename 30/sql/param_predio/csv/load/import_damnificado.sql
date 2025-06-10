truncate table av30_param_predio.damnificado;

load data infile '/Users/Shared/damnificado.csv'
into table av30_param_predio.damnificado
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    id_param,
    rol,
    @estado
) set
    estado = nullif(@estado, '');
commit;
