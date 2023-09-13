insert into av30_param_construccion.factor_comercial(
    id_proceso,
    cod_comuna,
    manzana,
    rol,
    num_linea,
    factor_guia,
    factor_corrector)

select 
    id_proceso,
    cod_comuna,
    manzana,
    rol,
    num_linea,
    factor_guia,
    factor_corrector
  from avaluo20.factor_comercial;
