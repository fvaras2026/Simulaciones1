insert into av30_general.exencion(
    codigo,
    nombre,
    factor,
    exencion_dfl2)
 
select 
    cod_exencion,
    descripcion,
    factor,
    exencion_dfl2
  from avaluo20.exencion;
