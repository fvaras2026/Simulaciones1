delete 
  from avaluo30.sin_sobretasa
 where id_proceso = -1;

load data infile 'import/param/sin_sobretasa.csv'
into table avaluo30.sin_sobretasa
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol
);
commit;
