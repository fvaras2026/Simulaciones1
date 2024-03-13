select 'id_param',
       'cod_clase',
       'depreciacion',
       'max_depreciacion'
 union all
select *
  from (
select id_param,
       cod_clase,
       depreciacion,
       max_depreciacion
  from av30_param_construccion.factor_depreciacion
 order by id_param, cod_clase) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_depreciacion.csv' 
fields terminated by '|' 
 lines terminated by '\n';
