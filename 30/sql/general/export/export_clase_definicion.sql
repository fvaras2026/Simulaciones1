select 'cod_clase',
       'descripcion',
       'tipo',
       'unidad'
 union all
select *
  from (
select cod_clase,
       descripcion,
       tipo,
       unidad
  from av30_general.clase_definicion
 order by cod_clase) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/clase_definicion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
