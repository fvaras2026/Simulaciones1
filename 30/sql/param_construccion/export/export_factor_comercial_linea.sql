select 'id_param',
       'rol',
       'num_linea',
       'factor_guia',
       'factor_corrector'
 union all
select *
  from (
select id_param,
       rol,
       num_linea,
       factor_guia,
       factor_corrector
  from av30_param_construccion.factor_comercial_linea
 order by id_param, rol, num_linea) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_comercial_linea.csv' 
fields terminated by '|' 
 lines terminated by '\n';
