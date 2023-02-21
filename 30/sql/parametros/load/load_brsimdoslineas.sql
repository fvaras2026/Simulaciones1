use avaluo30;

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

insert into log(texto) values('load_brsimdoslineas.sql: load into datos_linea_terreno realizado');
commit;
