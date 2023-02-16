truncate table avaluo30.condicion_construccion;

load data infile 'import/general/condicion_construccion.csv'
into table avaluo30.condicion_construccion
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
