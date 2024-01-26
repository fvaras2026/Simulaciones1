select 'codigo_exencion',
       'factor_exencion',
       'descripcion'
 union all
select *
  from (
select codigo,
       factor,
       nombre
  from av30_general.exencion_lineas
 order by 1
) t
  into outfile 'E:/REAV_SNE_2024/param/exencion_lineas.csv' 
fields terminated by '|' 
 lines terminated by '\n';
