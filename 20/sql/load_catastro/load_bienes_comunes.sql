use avaluo20_stage;

truncate table stg_bien_comun;

load data infile 'import/BRMAEBCM-REAV-2022.txt'
into table stg_bien_comun
character set utf8
fields terminated by '|'
lines terminated by '\n'
(eac,
 comuna,
 manzana,
 predio,
 eac_bc,
 comuna_bc,
 manzana_bc,
 predio_bc,
 @factor_prorrateo)
set 
 factor_prorrateo = replace(@factor_prorrateo, ',', '.')
;

insert into avaluo20.log(texto) values('load_bienes_comunes.sql: load into stg_bien_comun realizado');
commit;
