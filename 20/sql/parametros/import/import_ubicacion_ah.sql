delete 
  from avaluo20.ubicacion_ah
 where id_proceso = -1;

load data infile 'import/param/ubicacion_ah.csv'
into table avaluo20.ubicacion_ah
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @cod_comuna,
    @cod_ah,
    @cod_ubicacion
)
set cod_comuna = nullif(trim(@cod_comuna), ''),
    cod_ah = nullif(trim(@cod_ah), ''),
    cod_ubicacion = nullif(trim(@cod_ubicacion), '');
commit;
