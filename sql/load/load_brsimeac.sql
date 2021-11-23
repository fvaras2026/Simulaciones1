delete 
  from comuna_grupo_comunal
 where id_simulacion = -1;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/PLANOS_USUARIO/BRSIMEAC.txt' 
into table comuna_grupo_comunal
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 3, 5),
 cod_grupo_comunal = substr(@linea, 8, 2)
;

commit;
