select 'id_param',
       'rol'
 union all
select *
  from (
select ss.id_param,
       ss.rol
  from av30_param_giro.sin_sobretasa ss
  join av30_proceso.proceso s 
        on s.id_param_sin_sobretasa = ss.id_param
       and s.es_final = 1
 order by ss.id_param, ss.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sin_sobretasa.csv' 
fields terminated by '|' 
 lines terminated by '\n';
