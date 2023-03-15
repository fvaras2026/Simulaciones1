insert into av30_param_giro.tasa(
    id_proceso,
    cod_comuna,
    cod_destino,
    avaluo_desde,
    avaluo_hasta,
    es_final,
    tasa,
    descripcion)
 
select 
    id_proceso,
    cod_comuna,
    cod_destino,
    desde_avaluo,
    hasta_avaluo,
    es_final,
    tasa,
    descripcion
  from avaluo30._proceso_tasa;
