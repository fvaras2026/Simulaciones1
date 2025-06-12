select 'id_param',
       'rol'
 union all
select *
  from (
select sne.id_param,
       sne.rol
  from av30_param_predio.sne sne
  join av30_proceso.proceso s 
        on s.id_param_sne = sne.id_param
       and s.es_final = 1
 order by sne.id_param, sne.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/sne.csv' 
fields terminated by '|' 
 lines terminated by '\n';
