select 'moneda1',
       'moneda2',
       'factor_actualizacion'
 union all
select *
  from (
select moneda1,
       moneda2,
       factor_actualizacion
  from av30_general.cambio_moneda
 order by moneda1, moneda2) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/cambio_moneda.csv' 
fields terminated by '|' 
 lines terminated by '\n';
