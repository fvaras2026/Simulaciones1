select 'codigo_exencion',
       'factor_exencion',
       'descripcion',
       'es_dfl2'
 union all
select *
  from (
select codigo,
       factor,
       nombre,
       exencion_dfl2
  from av30_general.exencion
 order by 1
) t
  into outfile 'E:/REAV_SNE_2024/param/exencion_predios.csv' 
fields terminated by '|' 
 lines terminated by '\n';
