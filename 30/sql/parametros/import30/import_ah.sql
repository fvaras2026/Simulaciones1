insert into av30_param_terreno.area_homogenea(
    id_proceso,
    cod_comuna,
    cod_ah,
    nombre_ah,
    factor,
    superficie_maxima,
    valor_pesos,
    valor_uf)
 
select 
    id_proceso,
    cod_comuna,
    cod_ah,
    nombre_ah,
    factor,
    superficie_maxima,
    valor_pesos,
    valor_uf
  from avaluo30._area_homogenea;
