use avaluo30;

select 'id_simulacion',
       'eac',
       'simulacion',
       'tasa',
       'ajuste_terreno',
       'ajuste_construccion',
       'moneda_eac',
       'moneda_simulacion',
       'ipc_eac_simulacion',
       'activo'

 union all

select *
  from (
select p.id as id_simulacion,
       p.eac,
       p.nombre as simulacion,
       p.tasa,
       p.ajuste_terreno,
       p.ajuste_construccion,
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
