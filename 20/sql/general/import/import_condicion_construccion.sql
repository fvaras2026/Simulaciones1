truncate table avaluo20.condicion_linea_construccion;

load data infile 'import/general/condicion_construccion.csv'
into table avaluo20.condicion_linea_construccion
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_condicion, 
    @descripcion,
    factor
)
set descripcion = nullif(trim(@descripcion), '');
commit;
