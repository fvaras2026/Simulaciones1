truncate table av30_general.condicion_construccion;

load data infile '/Users/Shared/condicion_construccion.csv'
into table av30_general.condicion_construccion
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
