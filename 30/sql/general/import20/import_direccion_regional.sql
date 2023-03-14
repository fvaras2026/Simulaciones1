insert into av30_general.direccion_regional(
    codigo,
    nombre,
    orden)
 
select 
    cod_direccion_regional,
    nombre_direccion_regional,
    orden
  from avaluo20.direccion_regional;
