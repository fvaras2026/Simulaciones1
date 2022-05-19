use avaluo20;

delete from dfl2 where id_simulacion = -1;
commit;

load data infile 'import/PLANOS_USUARIO/BRTMPREBDFL2.txt' 
into table dfl2
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 rol = substr(@linea, 1, 15),
 fraccion_dfl2 = convert(substr(@linea, 21, 4), decimal(4)) / 10000.0
;

insert into log(texto) values('load_brtmprebdfl2.sql: load into dfl2 realizado');
commit;
