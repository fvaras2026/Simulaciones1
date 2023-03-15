insert into av30_param_terreno.factor_altura(
    id_proceso,
    cod_comuna,
    cod_ah,
    piso_desde,
    piso_hasta,
    factor)
 
select 
    id_proceso,
    cod_comuna,
    cod_ah,
    piso_desde,
    piso_hasta,
    factor
  from avaluo30._factor_altura;