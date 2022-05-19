use avaluo20;

delete 
  from area_homogenea
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSNETERR.txt' 
into table area_homogenea
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 1, 5),
 cod_ah = substr(@linea, 6, 6),
 nombre_ah = substr(@linea, 6, 6),
 valor_uf = convert(substr(@linea, 12, 8), decimal(8)) / 10000.0,
 superficie_maxima = convert(substr(@linea, 29, 9), decimal(9)),
 factor = 1
;

insert into log(texto) values('load_brsneterr.sql: load into area_homogenea realizado');
commit;

update area_homogenea a
  join factor_ah f
        on f.id_simulacion = -1
       and f.cod_ah = a.cod_ah
   set a.factor = f.factor
 where a.id_simulacion = -1;
  
insert into log(texto) values('load_brsneterr.sql: update area_homogenea realizado');
commit;