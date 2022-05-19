use avaluo20;

delete 
  from piso_comuna
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSIMFPISO.txt' 
into table piso_comuna
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 3, 5),
 piso = substr(@linea, 8, 2)
;

insert into log(texto) values('load_brsimfpiso.sql: load into piso_comuna realizado');
commit;
