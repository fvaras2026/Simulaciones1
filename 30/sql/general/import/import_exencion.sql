truncate table avaluo30.exencion;

load data infile 'import/general/exencion.csv'
into table avaluo30.exencion
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_exencion, 
    @descripcion,
    factor,
    exencion_dfl2
)
set descripcion = nullif(trim(@descripcion), '');
commit;
