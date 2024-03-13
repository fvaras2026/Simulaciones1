select 'codigo',
       'detalle',
       'nombre',
       'num_cuotas',
       'procesa_suelo',
       'procesa_terreno',
       'incluye_sobretasa',
       'incluye_adicional_025'
 union all
select *
  from (
select codigo,
       coalesce(detalle, ''),
       nombre,
       num_cuotas,
       procesa_suelo,
       procesa_terreno,
       incluye_sobretasa,
       incluye_adicional_025
  from av30_proceso.tipo_serie
 order by codigo, detalle) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/tipo_serie.csv' 
fields terminated by '|' 
 lines terminated by '\n';
