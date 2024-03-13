select 'cod_clase',
       'descripcion'
 union all
select *
  from (
select cod_clase,
       descripcion
  from av30_param_construccion.clase_construccion
 order by cod_clase) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/clase_construccion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
