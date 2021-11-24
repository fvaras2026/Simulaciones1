delete from datos_linea_terreno
 where id_simulacion = -1
   and rol is null
   and num_linea is null;

commit; 

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/PLANOS_USUARIO/BRSIMPLAMANZ.txt' 
into table datos_linea_terreno
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 1, 5),
 manzana = substr(@linea, 6, 5),
 cod_ah = substr(@linea, 11, 6),
 factor_guia_terreno = convert(substr(@linea, 17, 4), decimal(4)) / 100.0
;

commit;
