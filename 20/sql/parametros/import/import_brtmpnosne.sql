delete 
  from avaluo20.brtmpnosne
 where id_proceso = -1;

load data infile 'import/param/brtmpnosne.csv'
into table avaluo20.brtmpnosne
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol
);
commit;
