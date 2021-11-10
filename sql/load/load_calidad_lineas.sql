truncate table calidad_linea;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/CALIDAD_LINEA.csv' 
into table calidad_linea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@eac,
 cod_comuna,
 manzana,
 rol,
 num_linea,
 calidad)
;

commit;
