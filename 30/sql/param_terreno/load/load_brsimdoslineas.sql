-- TODO: actualizar la carga de datos de predio y lineas:
--       cargar en stage, y luego copiar hacia param_terreno,
--       filtrando y normalizando a rol CNP

delete 
  from avaluo30.datos_linea_terreno
 where id_proceso = -1
   and num_linea is not null;

load data infile 'import/PLANOS_USUARIO/BRSIMDOSLINEAS.txt' 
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
 factor_excepcion = convert(substr(@linea, 32, 3), decimal(3)) / 100.0,
 cod_excepcion = substr(@linea, 35, 2)
;

load data infile 'E:/REAV_SNE_2024/param/dos_lineas_SNE2024_20231228.csv'
into table av30_param_terreno.datos_linea
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(@comuna,
 @manzana,
 @predio,
 num_linea,
 cod_ah,
 factor_excepcion,
 cod_excepcion
)
set 
 id_proceso = -1,
 cod_comuna = lpad(@comuna, 5, '0'),
 manzana = lpad(@manzana, 5, '0'),
 rol = concat(lpad(@comuna, 5, '0'), lpad(@manzana, 5, '0'), lpad(@predio, 5, '0'))
 ;

update av30_param_terreno.datos_linea dl 
   set factor_excepcion = null
 where id_proceso = -1
   and factor_excepcion = 0;
