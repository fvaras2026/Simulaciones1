use avaluo20;

delete 
  from factor_ah
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSNECOEF.txt' 
into table factor_ah
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_ah = substr(@linea, 1, 6),
 factor = convert(substr(@linea, 7, 4), decimal(4)) / 100.0
;

insert into log(texto) values('load_brsnecoef.sql: load into factor_ah realizado');
commit;

-- se actualiza area_homogenea, por si este script se ejecutara con independencia del resto
update area_homogenea a
  join factor_ah f
        on f.id_simulacion = -1
       and f.cod_ah = a.cod_ah
   set a.factor = f.factor
 where a.id_simulacion = -1;
  
insert into log(texto) values('load_brsnecoef.sql: update area_homogenea realizado');
commit;
