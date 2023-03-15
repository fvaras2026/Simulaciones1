delete 
  from avaluo30.frente
 where id_proceso = -1;

load data infile 'import/param/frente.csv'
into table avaluo30.frente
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
