use avaluo20;

-- valor unitario para clase/calidad

delete 
  from calidad
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSIMCONS.txt' 
into table calidad
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_clase = trim(substr(@linea, 1, 2)),
 calidad = substr(@linea, 3, 1),
 valor_uf = convert(substr(@linea, 4, 8), decimal(8)) / 10000.0
;

insert into log(texto) values('load_brsimcons.sql: load into calidad realizado');
commit;
