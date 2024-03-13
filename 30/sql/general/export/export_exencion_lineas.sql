select 'codigo',
       'nombre',
       'factor'
 union all
select *
  from (
select codigo,
       nombre,
       factor
  from av30_general.exencion_lineas
 order by codigo
) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/exencion_lineas.csv' 
fields terminated by '|' 
 lines terminated by '\n';
