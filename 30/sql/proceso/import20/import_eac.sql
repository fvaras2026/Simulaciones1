insert into av30_proceso.eac(
    eac,
    serie,
    ano,
    descripcion,
    moneda,
    procesa_solo_sne)
 
select 
    eac,
    serie,
    ano,
    descripcion,
    moneda,
    0
  from avaluo20.eac;
