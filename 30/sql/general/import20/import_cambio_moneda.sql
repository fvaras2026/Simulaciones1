insert into av30_general.cambio_moneda(
    moneda1,
    moneda2,
    factor_actualizacion)
 
select 
    moneda1,
    moneda2,
    factor_actualizacion
  from avaluo20.cambio_moneda;
