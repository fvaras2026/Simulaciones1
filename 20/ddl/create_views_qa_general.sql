use qa;

/* drop views */

drop view if exists v_simulacion cascade;
drop view if exists v_tablas cascade;

/* create views */

create view v_simulacion as
select id,
       eac,
       origen,
       simulacion,
       tipo,
       es_final,
       descripcion,
       simulacion_catastro,
       id_simulacion_avaluo
  from avaluo20.simulacion
 order by id;

create view v_tablas as
select 
     table_schema as base, 
     table_name as tabla, 
     round(((data_length + index_length) / 1024 / 1024), 2) `tamano (MB)` 
from information_schema.tables 
order by (data_length + index_length) desc;
