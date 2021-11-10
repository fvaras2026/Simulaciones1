delete from factor_superficie where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/FACTOR_SUPERFICIE.csv' 
into table factor_superficie
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(@eac,
 id_simulacion,
 @cod_comuna,
 cod_ah,
 superficie_desde,
 superficie_hasta,
 factor)
set 
 cod_comuna = case when length(@cod_comuna) = 4 then concat('0', @cod_comuna) else @cod_comuna end
;

-- update factor_superficie
--    set superficie_hasta = null
--  where cod_comuna = '01201'
--    and cod_ah = 'TBB089'
--    and superficie_hasta = 1200;

commit;
