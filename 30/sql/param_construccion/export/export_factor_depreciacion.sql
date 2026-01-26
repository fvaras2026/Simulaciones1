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

select 'cod_clase',
       'depreciacion',
       'max_depreciacion'
 union all
select *
  from (
select clase,
       depreciacion,
       max_depreciacion
  from av30_param_construccion.factor_depreciacion
 where id_param = 394
 order by cod_clase) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/param/68/depreciacion.csv' 
fields terminated by ';' 
 lines terminated by '\n';
