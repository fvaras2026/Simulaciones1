select 'id_param',
       'cod_clase',
       'calidad',
       'valor'
 union all
select *
  from (
select id_param,
       cod_clase,
       calidad,
       valor
  from av30_param_construccion.valor_construccion
 order by id_param, cod_clase, calidad) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/valor_construccion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
