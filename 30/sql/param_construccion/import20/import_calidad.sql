insert into av30_param_construccion.calidad(
    id_proceso,
    cod_clase,
    calidad,
    valor_uf,
    -- valor_pesos,
    descripcion)
 
select 
    id_proceso,
    cod_clase,
    calidad,
    valor_uf,
    -- valor_pesos,
    descripcion
  from avaluo20.calidad;
