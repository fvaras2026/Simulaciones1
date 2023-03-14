insert into av30_general.clase_definicion(
    cod_clase,
    descripcion,
    tipo,
    unidad)
 
select 
    cod_clase,
    descripcion,
    tipo,
    unidad
  from avaluo20.clase_definicion;
