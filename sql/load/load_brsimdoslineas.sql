delete 
  from datos_linea_terreno
 where id_simulacion = -1
   and num_linea is not null;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/PLANOS_USUARIO/BRSIMDOSLINEAS.txt' 
into table datos_linea_terreno
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 3, 5),
 manzana = substr(@linea, 8, 5),
 rol = substr(@linea, 3, 15),
 num_linea = convert(substr(@linea, 18, 4), decimal(4)),
 cod_ah = substr(@linea, 22, 6),
 factor_guia_terreno = convert(substr(@linea, 28, 4), decimal(4)) / 100.0,
 factor_excepcion = convert(substr(@linea, 32, 4), decimal(4)) / 100.0,
 cod_excepcion = substr(@linea, 36, 2)
;

commit;
