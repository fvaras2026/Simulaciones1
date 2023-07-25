truncate table avaluo30.caso_excepcional;

load data infile 'import/general/casos_excepcionales.csv'
into table av30_general.caso_excepcional
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    codigo, 
    @nombre,
    @inicio_vigencia,
    @fin_vigencia,
    @ultima_modificacion,
    @eac,
    factor
)
set nombre = nullif(trim(@nombre), '');

commit;
