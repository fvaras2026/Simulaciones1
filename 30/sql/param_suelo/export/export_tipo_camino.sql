select 'codigo',
       'nombre',
       'nombre2'
 union all
select *
  from (
select codigo,
       nombre,
       nombre2
  from av30_param_suelo.tipo_camino
 order by codigo) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/tipo_camino.csv' 
fields terminated by '|' 
 lines terminated by '\n';
