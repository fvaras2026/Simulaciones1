truncate table stg_sobretasa;

delete 
  from brsimsobretasa
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSIMSOBRETASA.txt' 
into table stg_sobretasa
character set utf8
fields terminated by '|'
lines terminated by '\n'
(rol);

insert into log(texto) values('load_brsimsobretasa.sql: load into stg_sobretasa realizado');
commit;

insert into brsimsobretasa(rol)
select distinct rol from stg_sobretasa;

insert into log(texto) values('load_brsimsobretasa.sql: insert into brsimsobretasa realizado');
commit;
