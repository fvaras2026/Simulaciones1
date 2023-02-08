delete 
  from avaluo20.ubicacion
 where id_proceso = -1;

load data infile 'import/param/ubicacion.csv'
into table avaluo20.ubicacion
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    cod_ubicacion
);
commit;
