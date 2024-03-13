select 'id_param',
       'rol'
 union all
select *
  from (
select id_param,
       rol
  from av30_param_giro.sin_sobretasa
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/sin_sobretasa.csv' 
fields terminated by '|' 
 lines terminated by '\n';
