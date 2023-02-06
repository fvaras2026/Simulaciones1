use avaluo20;

delete 
  from frente
 where id_proceso = -1;

load data infile 'import/PLANOS_USUARIO/frente.csv' 
into table frente
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(@comuna,
 @manzana,
 @predio,
 num_linea,
 frente
)
set 
 rol = concat(lpad(@comuna, 5, '0'), lpad(@manzana, 5, '0'), lpad(@predio, 5, '0'))
;

insert into log(texto) values('load_frente.sql: load into frente realizado');
commit;
