select 'codigo',
       'nombre',
       'cod_direccion_regional'
 union all
select *
  from (
select codigo,
       nombre,
       cod_direccion_regional
  from av30_general.comuna
 order by codigo) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/comuna.csv' 
fields terminated by '|' 
 lines terminated by '\n';
