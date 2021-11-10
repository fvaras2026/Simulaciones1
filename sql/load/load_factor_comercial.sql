delete from factor_comercial where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/FACTOR_COMERCIAL.csv' 
into table factor_comercial
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 cod_comuna,
 manzana,
 rol,
 num_linea,
 factor_guia,
 factor_corrector)
;

commit;
