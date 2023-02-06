use avaluo20;

-- valor unitario en $ para clase/calidad

delete 
  from calidad_pesos
 where id_proceso = -1;

load data infile 'import/PLANOS_USUARIO/calidad_pesos.csv' 
into table calidad_pesos
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(eac,
 @ano,
 @semestre,
 @cod_clase,
 @calidad,
 valor_pesos,
 @c1,
 @c2,
 @c3,
 @c4,
 @c5,
 @c6
)
set 
 semestre = cast(concat(@ano, @semestre) as decimal(5,0)),
 cod_clase = trim(@cod_clase),
 calidad = cast(case when trim(@calidad) = '' then '0' else trim(@calidad) end as decimal(2,0)) 
;

insert into log(texto) values('load_calidad_pesos.sql: load into calidad_pesos realizado');
commit;
