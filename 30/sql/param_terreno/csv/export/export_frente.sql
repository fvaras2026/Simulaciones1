select 'id_param',
       'rol',
       'num_linea',
       'frente'
 union all
select *
  from (
select f.id_param,
       f.rol,
       f.num_linea,
       f.frente
  from av30_param_terreno.frente f
  join av30_proceso.proceso s 
        on s.id_param_frente = f.id_param
       and s.es_final = 1
 order by f.id_param, f.rol, f.num_linea) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/frente.csv' 
fields terminated by '|' 
 lines terminated by '\n';
