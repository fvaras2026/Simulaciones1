insert into av30_param_terreno.factor_frente_fondo(
    id_proceso,
    cuociente_desde,
    cuociente_hasta,
    factor)
 
select 
    id_proceso,
    inicio_cuo,
    fin_cuo,
    factor
  from avaluo30._factor_frente_fondo;