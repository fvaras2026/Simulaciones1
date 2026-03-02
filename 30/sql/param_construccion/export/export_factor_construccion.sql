select 'id_param',
       'cod_grupo_comunas',
       'factor'
 union all
select *
  from (
select id_param,
       cod_grupo_comunas,
       factor
  from av30_param_construccion.factor_grupo_comunal
 order by id_param, cod_grupo_comunas) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_grupo_comunal.csv' 
fields terminated by '|' 
 lines terminated by '\n';