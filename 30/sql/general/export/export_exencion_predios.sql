select 'codigo',
       'nombre',
       'factor',
       'exencion_dfl2'
 union all
select *
  from (
select codigo,
       nombre,
       factor,
       exencion_dfl2
  from av30_general.exencion
 order by codigo
) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/exencion_predios.csv' 
fields terminated by '|' 
 lines terminated by '\n';
