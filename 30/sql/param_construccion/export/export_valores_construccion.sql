select 'clase',
       'calidad',
       'valor'
 union all
select *
  from (
select cod_clase,
       calidad,
       valor_pesos 
  from av30_param_construccion.calidad
 where id_proceso = -1
 order by cod_clase, calidad) t
  into outfile 'E:/REAV_SNE_2024/param/valores_construccion.csv' 
fields terminated by ';' 
 lines terminated by '\n';
