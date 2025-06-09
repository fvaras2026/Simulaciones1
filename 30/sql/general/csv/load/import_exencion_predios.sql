truncate table av30_general.exencion;

load data infile '/Users/Shared/exencion_predios.csv'
into table av30_general.exencion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo, 
    @nombre,
    factor,
    exencion_dfl2
)
set nombre = nullif(trim(@nombre), '');
commit;
