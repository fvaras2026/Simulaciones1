delete 
  from avaluo30.calidad_uf
 where id_proceso = -1;

load data infile 'import/param/calidad_uf.csv'
into table avaluo30.calidad_uf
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
