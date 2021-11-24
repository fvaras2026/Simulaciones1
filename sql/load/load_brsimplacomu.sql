delete from ubicacion_ah
 where id_simulacion = -1;

commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/PLANOS_USUARIO/BRSIMPLACOMU.txt' 
into table ubicacion_ah
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 1, 5),
 cod_ah = substr(@linea, 6, 6),
 -- ajuste_altura = convert(substr(@linea, 12, 4), decimal(4)) / 100.0,
 cod_ubicacion = substr(@linea, 16, 1)
;

commit;
