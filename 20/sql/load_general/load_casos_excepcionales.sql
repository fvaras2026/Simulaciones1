use avaluo20;

truncate table caso_excepcional;

load data infile 'import/data/casos_excepcionales.csv' 
into table caso_excepcional
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(cod_excepcion,
 @descripcion,
 @skip1,
 @skip2,
 @skip3,
 @skip4,
 @factor) 
set 
 descripcion = trim(substr(@descripcion, 6, 500)),
 factor = replace(trim(@factor), ',', '.')
;

insert into log(texto) values('load_casos_excepcionales.sql: load into caso_excepcional realizado');
commit;