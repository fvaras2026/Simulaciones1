use avaluo30;

select 'id_simulacion',
       'simulacion',
       'eac',
       'nombre_simulacion',
       'tasa1',
       'tasa2',
       'ajuste_terreno',
       'ajuste_construccion',
       'beneficio_casa_patronal',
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
       p.tasa1,
       coalesce(p.tasa2, ''),
       p.ajuste_terreno,
       p.ajuste_construccion,
       p.beneficio_casa_patronal,
       p.moneda_eac,
       p.moneda_simulacion,
       p.ipc_eac_simulacion,
       1 as activo

  from avaluo30.v_proceso_export exp
  join avaluo30.v_proceso_param p
        on p.id = exp.id
 order by p.nombre) t

  into outfile 'export/sas/simulaciones.csv' 
fields optionally enclosed by '"' 
terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
