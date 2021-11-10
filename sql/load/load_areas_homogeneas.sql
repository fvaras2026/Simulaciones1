delete from area_homogenea where id_simulacion = -1;
commit;

-- load data infile '/Users/juancla/Proyectos/sii/simulaciones/data/AREA_HOMOGENEA.csv' 
load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/AREA_HOMOGENEA.csv' 
into table area_homogenea
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 @cod_comuna,
 cod_ah,
 nombre_ah,
 factor,
 superficie_maxima,
 valor_uf)
set 
 cod_comuna = case when length(@cod_comuna) = 4 then concat('0', @cod_comuna) else @cod_comuna end
;

commit;
