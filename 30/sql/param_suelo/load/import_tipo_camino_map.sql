delete 
  from av30_param_suelo.rebaja_camino
 where id_proceso = -1;

load data infile 'import/param/suelo/tipo_camino_map.csv'
into table av30_param_suelo.tipo_camino_map
character set utf8
fields terminated by ','
lines terminated by '\n'
ignore 1 rows
(
    codigo1,
    codigo2
);
commit;
