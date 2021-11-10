delete from comuna_grupo_comunal where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/COMUNA_GRUPO_COMUNAL.csv' 
into table comuna_grupo_comunal
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 cod_grupo_comunal,
 cod_comuna)
;

commit;
