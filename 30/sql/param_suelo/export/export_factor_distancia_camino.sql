select 'id_param',
       'cod_grupo_comunas',
       'tipo_camino',
       'distancia_desde',
       'distancia_hasta',
       'porcentaje_rebaja'
 union all
select *
  from (
select id_param,
       coalesce(cod_grupo_comunas, ''),
       tipo_camino,
       distancia_desde,
       coalesce(distancia_hasta, ''),
       porcentaje_rebaja
  from av30_param_suelo.factor_distancia_camino
 order by id_param, cod_grupo_comunas, tipo_camino, distancia_desde) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_distancia_camino.csv' 
fields terminated by '|' 
 lines terminated by '\n';
