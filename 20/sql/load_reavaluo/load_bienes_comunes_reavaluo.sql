use avaluo20_stage;

truncate table stg_sim_bien_comun;

load data infile 'import/SIMPARBCM-REAV-2022.txt' 
into table stg_sim_bien_comun
character set utf8
fields terminated by '|'
lines terminated by '\n'
ignore 1 rows
(eac,
 comuna,
 manzana,
 predio,
 eac_bc,
 comuna_bc,
 manzana_bc,
 predio_bc,
 cnp,
 pos,
 @factor_prorrateo)
set 
 factor_prorrateo = replace(@factor_prorrateo, ',', '.')
;

insert into avaluo20.log(texto) values('load_bienes_comunes_reavaluo.sql: load into stg_sim_bien_comun realizado');
commit;
