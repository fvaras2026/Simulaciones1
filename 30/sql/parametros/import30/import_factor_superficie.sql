insert into av30_param_terreno.factor_superficie(
    id_proceso,
    cod_comuna,
    cod_ah,
    superficie_desde,
    superficie_hasta,
    factor)
 
select 
    id_proceso,
    cod_comuna,
    cod_ah,
    superficie_desde,
    superficie_hasta,
    factor
  from avaluo30._factor_superficie;