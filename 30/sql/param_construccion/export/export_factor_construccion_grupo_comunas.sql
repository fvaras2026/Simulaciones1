select 'id_param',
       'cod_comuna',
       'cod_grupo_comunas'
 union all
select *
  from (
select id_param,
       cod_comuna,
       cod_grupo_comunas
  from av30_param_construccion.factor_construccion_grupo_comunas
 order by id_param, cod_comuna) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_construccion_grupo_comunas.csv' 
fields terminated by '|' 
 lines terminated by '\n';
