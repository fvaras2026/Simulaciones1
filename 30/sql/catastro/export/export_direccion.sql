select 'rol',
       'direccion'
 union all
select *
  from (
select rol,
       direccion
  from av30_catastro.direccion
 order by rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/direccion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
