select 'id_param',
       'rol',
       'estado'
 union all
select *
  from (
select id_param,
       rol,
       estado
  from av30_param_predio.damnificado
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/damnificado.csv' 
fields terminated by '|' 
 lines terminated by '\n';
