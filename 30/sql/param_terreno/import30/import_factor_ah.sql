insert into av30_param_terreno.factor_ah(
    id_proceso,
    cod_ah,
    factor)
 
select 
    id_proceso,
    cod_ah,
    factor
  from avaluo30._factor_ah;