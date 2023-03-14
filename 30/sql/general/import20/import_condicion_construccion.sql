insert into av30_general.condicion_construccion(
    codigo,
    nombre,
    factor)
 
select 
    cod_condicion,
    descripcion,
    factor
  from avaluo20.condicion_linea_construccion;
