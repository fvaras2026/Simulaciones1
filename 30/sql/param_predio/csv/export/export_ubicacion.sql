select 'id_param',
       'rol',
       'cod_ubicacion'
 union all
select *
  from (
select u.id_param,
       u.rol,
       u.cod_ubicacion
  from av30_param_predio.ubicacion u
  join av30_proceso.proceso s 
        on s.id_param_ubicacion = u.id_param
       and s.es_final = 1
 order by u.id_param, u.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/ubicacion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
