insert into av30_proceso.eac_base(
    id_proceso,
    eac_base,
    factor_avaluo_global,
    procesar)
 
select 
    id_proceso,
    eac_base,
    factor_avaluo_global,
    procesar
  from avaluo30._eac_base;
