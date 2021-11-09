-- 08/nov/2021
alter table sim_linea add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end);
alter table sim_linea add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end);
alter table sim_predio add manzana_actual varchar(5);
alter table sim_predio add num_predio_actual varchar(5);