select 'moneda1',
       'moneda2',
       'ipc'

 union all

select moneda1_nombre moneda1,
       moneda2_nombre moneda2,
       factor_actualizacion ipc
  from av30_general.cambio_moneda
 
  into outfile 'export/sas/ipc.csv' 
fields terminated by ';' 
 lines terminated by '\n';
