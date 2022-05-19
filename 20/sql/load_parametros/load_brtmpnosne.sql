use avaluo20;

delete 
  from brtmpnosne
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRTMPNOSNE.txt' 
into table brtmpnosne
character set utf8
fields terminated by '|'
lines terminated by '\n'
(rol)
;

insert into log(texto) values('load_brtmpnosne.sql: load into brtmpnosne realizado');
commit;
