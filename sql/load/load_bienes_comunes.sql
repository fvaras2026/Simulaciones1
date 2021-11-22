load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/BRMAEBCM-REAV-2022.txt'
-- load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/SIMPARBCM-REAV-2022.txt' 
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

commit;
