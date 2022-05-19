use avaluo20;

-- factor altura

delete 
  from factor_altura
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSIMALTURA.txt' 
into table factor_altura
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 1, 5),
 cod_ah = substr(@linea, 6, 6),
 piso_desde = substr(@linea, 12, 3),
 piso_hasta = substr(@linea, 15, 3),
 factor = convert(substr(@linea, 18, 3), decimal(3)) / 100.0
;

insert into log(texto) values('load_brsimaltura.sql: load into factor_altura realizado');
commit;
