truncate table avaluo20.caso_excepcional;

load data infile 'import/general/caso_excepcional.csv'
into table avaluo20.caso_excepcional
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_excepcion, 
    @descripcion,
    factor
)
set descripcion = nullif(trim(@descripcion), '');

commit;
