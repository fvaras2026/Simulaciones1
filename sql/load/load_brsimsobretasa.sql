delete 
  from brsimsobretasa
 where id_simulacion = -1;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/46/PLANOS_USUARIO/BRSIMSOBRETASA.txt' 
into table brsimsobretasa
character set utf8
fields terminated by '|'
lines terminated by '\n'
(rol)
;

commit;
