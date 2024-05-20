load data infile 'E:/Reavaluo_SNE_2023/REAV_NOAGRICOLA_2022/sim98/SIMPARBCM-REAV-2022.csv' 
into table av30_stage.simparbcm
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

commit;
