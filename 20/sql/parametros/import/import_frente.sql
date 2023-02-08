delete 
  from avaluo20.frente
 where id_proceso = -1;

load data infile 'import/param/frente.csv'
into table avaluo20.frente
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    rol,
    num_linea,
    frente
);
commit;
