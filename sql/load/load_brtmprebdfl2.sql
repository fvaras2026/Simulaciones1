delete from dfl2 where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/PLANOS_USUARIO/BRTMPREBDFL2.txt' 
into table dfl2
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 rol = substr(@linea, 1, 15),
 fraccion_dfl2 = convert(substr(@linea, 20, 4), decimal(4)) / 10000.0
;

commit;
