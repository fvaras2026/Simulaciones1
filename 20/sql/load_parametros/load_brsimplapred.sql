use avaluo20;

delete 
  from datos_linea_terreno
 where id_simulacion = -1
   and rol is not null
   and num_linea is null;

load data infile 'import/PLANOS_USUARIO/BRSIMPLAPRED.txt' 
into table datos_linea_terreno
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 1, 5),
 manzana = substr(@linea, 6, 5),
 rol = substr(@linea, 1, 15),
 cod_ah = substr(@linea, 16, 6),
 factor_guia_terreno = convert(substr(@linea, 22, 4), decimal(4)) / 100.0,
 factor_excepcion = convert(substr(@linea, 26, 4), decimal(4)) / 100.0,
 cod_excepcion = substr(@linea, 30, 2)
;

insert into log(texto) values('load_brsimplapred.sql: load into datos_linea_terreno realizado');
commit;
