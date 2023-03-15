insert into av30_param_construccion.grupo_comunas(
    id_proceso,
    cod_grupo_comunas,
    factor)
 
select 
    id_proceso,
    cod_grupo_comunal,
    factor
  from avaluo30._grupo_comunal;
