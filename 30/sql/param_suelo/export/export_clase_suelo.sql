select 'codigo',
       'nombre'
 union all
select *
  from (
select codigo,
       nombre
  from av30_param_suelo.clase_suelo
 order by codigo) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/clase_suelo.csv' 
fields terminated by '|' 
 lines terminated by '\n';
