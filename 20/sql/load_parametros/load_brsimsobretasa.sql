use avaluo20;

truncate table avaluo20_stage.stg_sobretasa;

delete 
  from avaluo20.brsimsobretasa
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRSIMSOBRETASA.txt' 
into table avaluo20_stage.stg_sobretasa
character set utf8
fields terminated by '|'
lines terminated by '\n'
(rol);

insert into log(texto) values('load_brsimsobretasa.sql: load into stg_sobretasa realizado');
commit;

insert into avaluo20.brsimsobretasa(rol)
select distinct rol from avaluo20_stage.stg_sobretasa;

insert into log(texto) values('load_brsimsobretasa.sql: insert into brsimsobretasa realizado');
commit;
