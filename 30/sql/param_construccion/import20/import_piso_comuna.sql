insert into av30_param_construccion.piso_comuna(
    id_proceso,
    cod_comuna,
    piso)
 
select 
    id_proceso,
    cod_comuna,
    piso
  from avaluo20.piso_comuna;
