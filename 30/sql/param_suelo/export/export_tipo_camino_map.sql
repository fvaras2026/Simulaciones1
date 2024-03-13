select 'codigo1',
       'codigo2'
 union all
select *
  from (
select codigo1,
       codigo2
  from av30_param_suelo.tipo_camino_map
 order by codigo1) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/tipo_camino_map.csv' 
fields terminated by '|' 
 lines terminated by '\n';
