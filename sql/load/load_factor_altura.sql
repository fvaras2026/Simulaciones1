delete from factor_altura where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/FACTOR_ALTURA.csv' 
into table factor_altura
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 cod_comuna,
 cod_ah,
 piso_desde,
 piso_hasta,
 factor)
;

commit;
