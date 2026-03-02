select 'id_param',
       'cod_comuna',
       'cod_grupo_comunas'
 union all
select *
  from (
select id_param,
       cod_comuna,
       cod_grupo_comunas
  from av30_param_construccion.grupo_comunal
 order by id_param, cod_comuna) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/grupo_comunal.csv' 
fields terminated by '|' 
 lines terminated by '\n';
