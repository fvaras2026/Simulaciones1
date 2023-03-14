insert into av30_general.comuna(
    codigo,
    nombre,
    cod_direccion_regional)
 
select 
    cod_comuna,
    nombre_comuna,
    cod_direccion_regional
  from avaluo20.comuna;
