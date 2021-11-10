delete from factor_avaluo_global where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/FACTOR_AVALUO_GLOBAL.csv' 
into table factor_avaluo_global
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 eac_origen,
 factor)
;

commit;
