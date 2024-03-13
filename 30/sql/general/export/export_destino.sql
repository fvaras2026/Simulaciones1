select 'codigo',
       'nombre'
 union all
select *
  from (
select codigo,
       nombre
  from av30_general.destino
 order by codigo) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/destino.csv' 
fields terminated by '|' 
 lines terminated by '\n';
