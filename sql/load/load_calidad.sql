delete from calidad where id_simulacion = -1;
commit;

load data infile '/Users/juancla/Proyectos/sii/simulaciones/simulaciones/90/csv/CALIDAD.csv' 
into table calidad
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(id_simulacion,
 cod_clase,
 calidad,
 valor_uf,
 descripcion)
;

commit;
