delete from datos_linea_terreno where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/FACTOR_PREDIO_AH.csv' 
into table datos_linea_terreno
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 cod_comuna,
 cod_ah,
 manzana,
 rol,
 cod_excepcion,
 factor_excepcion,
 factor_guia_terreno)
;

/*
update datos_linea_terreno
   set cod_comuna = concat('0', cod_comuna)
 where length(cod_comuna) < 5;

update datos_linea_terreno
   set manzana = concat('0', manzana)
 where length(manzana) < 5;
*/

commit;
