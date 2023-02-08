delete 
  from avaluo20.calidad
 where id_proceso = -1;

load data infile 'import/param/calidad.csv'
into table avaluo20.calidad
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase,
    calidad,
    valor_uf,
    @descripcion
)
set descripcion = nullif(trim(@descripcion), '');
commit;
