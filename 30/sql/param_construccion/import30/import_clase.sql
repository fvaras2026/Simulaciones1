insert into av30_param_construccion.clase(
    id_proceso,
    cod_clase,
    tipo,
    depreciacion,
    max_depreciacion,
    descripcion)
 
select 
    id_proceso,
    cod_clase,
    tipo,
    depreciacion,
    max_depreciacion,
    descripcion
  from avaluo30._clase;
