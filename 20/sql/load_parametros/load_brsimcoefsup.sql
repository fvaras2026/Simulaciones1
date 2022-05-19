use avaluo20;

-- factor superficie

delete 
  from factor_superficie
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSIMCOEFSUP.txt' 
into table factor_superficie
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 cod_comuna = substr(@linea, 1, 5),
 cod_ah = substr(@linea, 6, 6),
 superficie_desde = substr(@linea, 12, 9),
 superficie_hasta = substr(@linea, 21, 9),
 factor = convert(substr(@linea, 30, 4), decimal(4)) / 100.0
;

insert into log(texto) values('load_brsimcoefsup.sql: load into factor_superficie realizado');
commit;

update factor_superficie f
  left join factor_superficie x
        on x.id_simulacion = -1
       and x.cod_comuna = f.cod_comuna
       and x.cod_ah = f.cod_ah
       and x.superficie_desde > f.superficie_desde
   set f.superficie_hasta = null
 where f.id_simulacion = -1
   and x.id_simulacion is null;

insert into log(texto) values('load_brsimcoefsup.sql: update factor_superficie realizado');
commit;
