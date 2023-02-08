delete 
  from avaluo20.comuna_grupo_comunal
 where id_proceso = -1;

load data infile 'import/param/comuna_grupo_comunal.csv'
into table avaluo20.comuna_grupo_comunal
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    cod_comuna,
    cod_grupo_comunal
);
commit;
