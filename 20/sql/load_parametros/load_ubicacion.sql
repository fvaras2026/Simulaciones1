use avaluo20;

delete 
  from ubicacion
 where id_proceso = -1;

load data infile 'import/PLANOS_USUARIO/ubicacion.csv' 
into table ubicacion
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(@comuna,
 @manzana,
 @predio,
 cod_ubicacion
)
set 
 rol = concat(lpad(@comuna, 5, '0'), lpad(@manzana, 5, '0'), lpad(@predio, 5, '0'))
;

insert into log(texto) values('load_ubicacion.sql: load into ubicacion realizado');
commit;
