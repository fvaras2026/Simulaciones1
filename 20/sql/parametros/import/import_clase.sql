delete 
  from avaluo20.clase
 where id_proceso = -1;

load data infile 'import/param/clase.csv'
into table avaluo20.clase
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    cod_clase,
    tipo,
    depreciacion,
    max_depreciacion,
    @descripcion
)
set descripcion = nullif(trim(@descripcion), '');
commit;
