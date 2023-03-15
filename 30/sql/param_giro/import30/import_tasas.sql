insert into av30_param_giro.tasas(
    id_proceso,
    cod_comuna,
    cod_destino,
    es_final,
    avaluo1,
    tasa1,
    avaluo2,
    tasa2,
    descripcion)
 
select 
    id_proceso,
    cod_comuna,
    cod_destino,
    es_final,
    avaluo1,
    tasa1,
    avaluo2,
    tasa2,
    descripcion
  from avaluo30._proceso_tasa_2;
