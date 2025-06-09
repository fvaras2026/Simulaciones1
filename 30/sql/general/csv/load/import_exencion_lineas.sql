truncate table av30_general.exencion_lineas;

load data infile '/Users/Shared/exencion_lineas.csv'
into table av30_general.exencion_lineas
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo, 
    @nombre,
    factor
)
set nombre = nullif(trim(@nombre), '');
commit;
