insert into av30_proceso.tasas(
    eac,
    cod_comuna,
    cod_destino,
    avaluo1,
    tasa1,
    avaluo2,
    tasa2)
 
select 
    eac,
    cod_comuna,
    cod_destino,
    avaluo1,
    tasa1,
    avaluo2,
    tasa2
  from avaluo20.eac_tasa_2;
