use avaluo;

/* drop views */

drop view if exists v_tablas cascade;

/* create views */

create view v_tablas as
select 
     table_schema as base, 
     table_name as tabla, 
     round(((data_length + index_length) / 1024 / 1024), 2) `tamano (MB)` 
from information_schema.tables 
order by (data_length + index_length) desc;
