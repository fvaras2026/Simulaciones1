insert into av30_param_giro.beneficio_adulto_mayor(
    id_proceso,
    rol,
    contribucion_neta,
    contribucion_adicional,
    contribucion_sobretasa)
 
select 
    id_proceso,
    rol,
    contribucion_neta,
    contribucion_adicional,
    contribucion_sobretasa
  from avaluo30._beneficio_adulto_mayor;
