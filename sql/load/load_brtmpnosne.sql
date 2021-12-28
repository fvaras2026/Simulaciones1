delete 
  from brtmpnosne
 where id_simulacion = -1;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/PLANOS_USUARIO/BRTMPNOSNE.txt' 
into table brtmpnosne
character set utf8
fields terminated by '|'
lines terminated by '\n'
(rol)
;

commit;
