use av30_param_construccion;

-- valor unitario en $ para clase/calidad

delete 
  from av30_param_construccion.calidad
 where id_proceso = -1;

load data infile 'import/param/construccion/calidad.csv' 
into table av30_param_construccion.calidad
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(@cod_clase,
 @calidad,
 -- @valor_uf,
 @valor_pesos
 -- @columna_que_sobra
)
set 
 cod_clase = trim(@cod_clase),
 calidad = cast(case when trim(@calidad) = '' then '0' else trim(@calidad) end as decimal(2,0)),
 -- valor_uf = nullif(trim(@valor_uf), ''),
 valor_pesos = nullif(trim(@valor_pesos), '')
;

insert into avaluo30.log(texto) values('load_calidad.sql: load into calidad realizado');
commit;
