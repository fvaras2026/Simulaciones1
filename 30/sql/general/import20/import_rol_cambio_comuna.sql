insert into av30_general.rol_cambio_comuna(
    rol_cnp,
    cod_comuna_cnp,
    manzana_cnp,
    num_predio_cnp,
    rol_actual,
    cod_comuna_actual,
    manzana_actual,
    num_predio_actual)
 
select 
    rol_cnp,
    cod_comuna_cnp,
    manzana_cnp,
    num_predio_cnp,
    rol_actual,
    cod_comuna_actual,
    manzana_actual,
    num_predio_actual
  from avaluo20.rol_cambio_comuna;
