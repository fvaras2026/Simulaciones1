insert into av30_general.caso_excepcional(
    codigo,
    nombre,
    factor)
 
select 
    cod_excepcion,
    descripcion,
    factor
  from avaluo20.caso_excepcional;
