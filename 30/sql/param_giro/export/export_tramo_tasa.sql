select 'id_param',
       'cod_comuna',
       'cod_destino',
       'avaluo_desde',
       'avaluo_hasta',
       'tasa_ref',
       'param_avaluo_desde_reemplazo',
       'param_avaluo_hasta_reemplazo',
       'param_tasa_reemplazo'
 union all
select *
  from (
select id_param,
       coalesce(cod_comuna, ''),
       coalesce(cod_destino, ''),
       avaluo_desde,
       coalesce(avaluo_hasta, ''),
       tasa_ref,
       coalesce(param_avaluo_desde_reemplazo, ''),
       coalesce(param_avaluo_hasta_reemplazo, ''),
       coalesce(param_tasa_reemplazo, '')
  from av30_param_giro.tramo_tasa
 order by id_param, cod_comuna, cod_destino, avaluo_desde) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/tramo_tasa.csv' 
fields terminated by '|' 
 lines terminated by '\n';
