insert into av30_param_construccion.comuna_grupo_comunas(
    id_proceso,
    cod_comuna,
    cod_grupo_comunas)
 
select 
    id_proceso,
    cod_comuna,
    cod_grupo_comunal
  from avaluo30._comuna_grupo_comunal;
