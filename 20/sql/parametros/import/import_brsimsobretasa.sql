delete 
  from avaluo20.brsimsobretasa
 where id_proceso = -1;

load data infile 'import/param/brsimsobretasa.csv'
into table avaluo20.brsimsobretasa
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol
);
commit;
