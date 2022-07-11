use avaluo20;

delete 
  from beneficio_adulto_mayor
 where id_simulacion = -1;

load data infile 'import/PLANOS_USUARIO/BRTMPADUMAY.txt' 
into table beneficio_adulto_mayor
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@linea)
set 
 rol = substr(@linea, 1, 15),
 contribucion_neta = convert(substr(@linea, 16, 13), decimal(13)),
 contribucion_adicional = convert(substr(@linea, 29, 13), decimal(13))
 contribucion_sobretasa = convert(substr(@linea, 42, 13), decimal(13))
;

insert into log(texto) values('load_brtmpdumay.sql: load into beneficio_adulto_mayor realizado');
commit;
