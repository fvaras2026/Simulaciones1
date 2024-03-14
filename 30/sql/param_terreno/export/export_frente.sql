select 'id_param',
       'rol',
       'num_linea',
       'frente'
 union all
select *
  from (
select id_param,
       rol,
       num_linea,
       frente
  from av30_param_terreno.frente
 order by id_param, rol, num_linea) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/frente.csv' 
fields terminated by '|' 
 lines terminated by '\n';
