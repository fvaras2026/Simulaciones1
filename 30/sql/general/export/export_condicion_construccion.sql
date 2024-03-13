select 'codigo',
       'nombre',
       'factor'
 union all
select *
  from (
select codigo,
       nombre,
       factor
  from av30_general.condicion_construccion
 order by codigo) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/condicion_construccion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
