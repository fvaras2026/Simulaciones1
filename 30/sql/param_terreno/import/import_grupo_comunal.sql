delete 
  from avaluo30.grupo_comunal
 where id_proceso = -1;

load data infile 'import/param/grupo_comunal.csv'
into table avaluo30.grupo_comunal
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    cod_grupo_comunal,
    factor
);
commit;
