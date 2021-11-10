delete from piso_comuna where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/PISO_COMUNA.csv' 
into table piso_comuna
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 @cod_comuna,
 piso)
set 
 cod_comuna = case when length(@cod_comuna) = 4 then concat('0', @cod_comuna) else @cod_comuna end
;

commit;
