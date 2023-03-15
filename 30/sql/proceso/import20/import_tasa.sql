insert into av30_proceso.tasa(
    eac,
    cod_comuna,
    cod_destino,
    avaluo_desde,
    avaluo_hasta,
    tasa)
 
select 
    eac,
    cod_comuna,
    cod_destino,
    desde_avaluo,
    hasta_avaluo,
    tasa
  from avaluo20.eac_tasa;
