use avaluo20;

-- factor comercial

delete 
  from factor_comercial
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSIMCFCCOM.txt' 
into table factor_comercial
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 1, 5),
 manzana = substr(@linea, 6, 5),
 rol = substr(@linea, 1, 15),
 num_linea = substr(@linea, 16, 4),
 factor_guia = convert(substr(@linea, 20, 4), decimal(4)) / 100.0,
 factor_corrector = convert(substr(@linea, 24, 4), decimal(4)) / 100.0
;

insert into log(texto) values('load_brsimcfccom.sql: load into factor_comercial realizado');
commit;
