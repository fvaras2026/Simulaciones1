truncate table avaluo20.destino;

load data infile 'import/general/destino.csv'
into table avaluo20.destino
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_destino, 
    @descripcion
)
set descripcion = nullif(trim(@descripcion), '');
commit;
