select 'id_param',
       'rol',
       'cod_ubicacion'
 union all
select *
  from (
select id_param,
       rol,
       cod_ubicacion
  from av30_param_predio.ubicacion
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/ubicacion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
