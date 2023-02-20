delete 
  from avaluo30.sne
 where id_proceso = -1;

load data infile 'import/param/sne.csv'
into table avaluo30.sne
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol
);
commit;
