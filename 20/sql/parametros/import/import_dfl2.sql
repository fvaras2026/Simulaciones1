delete 
  from avaluo20.dfl2
 where id_proceso = -1;

load data infile 'import/param/dfl2.csv'
into table avaluo20.dfl2
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    @fraccion_dfl2
)
set fraccion_dfl2 = nullif(trim(@fraccion_dfl2), '');
commit;
