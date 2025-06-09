truncate table av30_general.caso_excepcional;

load data infile '/Users/Shared/caso_excepcional.csv'
into table av30_general.caso_excepcional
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
