insert into av30_param_terreno.datos_linea(
    id_proceso,
    cod_comuna,
    manzana,
    rol,
    num_linea,
    cod_ah,
    cod_excepcion,
    factor_excepcion,
    factor_guia_terreno)
 
select 
    id_proceso,
    cod_comuna,
    manzana,
    rol,
    num_linea,
    cod_ah,
    cod_excepcion,
    factor_excepcion,
    factor_guia_terreno
  from avaluo30._datos_linea_terreno;