truncate table av30_general.destino;

load data infile '/Users/Shared/destino.csv'
into table av30_general.destino
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo, 
    @nombre
)
set nombre = nullif(trim(@nombre), '');
commit;
