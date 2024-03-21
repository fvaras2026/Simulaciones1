select 'id_param',
       'rol',
       'tipo_sne_carta'
 union all
select *
  from (
select id_param,
       rol,
       tipo_sne_carta
  from av30_param_predio.tipo_sne_carta
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/tipo_sne_carta.csv' 
fields terminated by '|' 
 lines terminated by '\n';
