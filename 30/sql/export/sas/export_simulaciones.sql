select 'id_simulacion',
       'simulacion',
       'eac',
       'nombre_simulacion',
       'avaluo1',
       'tasa1',
       'avaluo2',
       'tasa2',
       'ajuste_terreno',
       'ajuste_construccion',
       'beneficio_casa_patronal',
       'ano_eac',
       'moneda_eac',
       'moneda_simulacion',
       'ipc_eac_simulacion',
       'activo'
 union all
select *
  from (
select p.id as id_simulacion,
       p.simulacion,
       p.eac,
       p.descripcion as nombre_simulacion,
       p.avaluo1,
       p.tasa1,
       coalesce(p.avaluo2, '') as avaluo2,
       coalesce(p.tasa2, '') as tasa2,
       p.ajuste_terreno,
       p.ajuste_construccion,
       round(p.beneficio_casa_patronal * coalesce(ipc_const.factor_actualizacion, 1)) as beneficio_casa_patronal,
       p.ano_eac,
       p.moneda_eac,
       p.moneda_simulacion,
       p.ipc_eac_simulacion,
       1 as activo
  from avaluo30.v_proceso_export s
  join avaluo30.v_proceso_param p
        on p.id = s.id
  left join av30_general.cambio_moneda ipc_const
        on ipc_const.moneda1 = s.moneda_construccion
       and ipc_const.moneda2 = s.moneda_simulacion
 order by p.simulacion) t
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/simulaciones.csv' 
  into outfile 'export/sas/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
