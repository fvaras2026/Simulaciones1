select 'rol',
       'propietario'
 union all
select *
  from (
select rol,
       propietario
  from av30_catastro.propietario
 order by rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/propietario.csv' 
fields terminated by '|' 
 lines terminated by '\n';
