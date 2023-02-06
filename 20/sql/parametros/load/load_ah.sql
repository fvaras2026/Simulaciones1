use avaluo20;

delete 
  from area_homogenea
 where id_proceso = -1;

load data infile 'import/PLANOS_USUARIO/ah.csv' 
into table area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
ignore 1 rows
(@eac,
 @cod_comuna,
 @cod_ah,
 @sup_min,
 superficie_maxima,
 valor_uf)
set 
 cod_comuna = lpad(@cod_comuna, 5, '0'),
 cod_ah = @cod_ah,
 nombre_ah = @cod_ah,
 factor = 1
;

insert into log(texto) values('load_ah.sql: load into area_homogenea realizado');
commit;

update area_homogenea a
  join factor_ah f
        on f.id_proceso = -1
       and f.cod_ah = a.cod_ah
   set a.factor = f.factor
 where a.id_proceso = -1;
  
insert into log(texto) values('load_ah.sql: update area_homogenea realizado');
commit;