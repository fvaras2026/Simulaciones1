insert into av30_param_predio.ubicacion(
    id_proceso,
    rol,
    cod_ubicacion)
 
select 
    id_proceso,
    rol,
    cod_ubicacion
  from avaluo20.ubicacion;
