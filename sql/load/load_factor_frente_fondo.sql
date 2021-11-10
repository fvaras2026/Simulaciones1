delete from factor_frente_fondo where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/FACTOR_FRENTE_FONDO.csv' 
into table factor_frente_fondo
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 inicio_cuo,
 fin_cuo,
 factor)
;

-- update factor_frente_fondo
--    set fin_cuo = null
--  where id_simulacion = -1
--    and factor = 1;

commit;
