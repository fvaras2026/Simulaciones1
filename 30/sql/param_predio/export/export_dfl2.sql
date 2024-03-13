select 'id_param',
       'rol',
       'fraccion_dfl2'
 union all
select *
  from (
select id_param,
       rol,
       fraccion_dfl2
  from av30_param_predio.dfl2
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/dfl2.csv' 
fields terminated by '|' 
 lines terminated by '\n';
