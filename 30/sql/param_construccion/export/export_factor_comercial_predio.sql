select 'id_param',
       'rol',
       'factor_guia',
       'factor_corrector'
 union all
select *
  from (
select id_param,
       rol,
       factor_guia,
       factor_corrector
  from av30_param_construccion.factor_comercial_predio
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_comercial_predio.csv' 
fields terminated by '|' 
 lines terminated by '\n';