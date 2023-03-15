insert into av30_param_construccion.calidad_linea(
    id_proceso,
    cod_comuna,
    manzana,
    rol,
    num_linea,
    calidad)
 
select 
    id_proceso,
    cod_comuna,
    manzana,
    rol,
    num_linea,
    calidad
  from avaluo30._calidad_linea;
