select 'moneda1',
       'moneda2',
       'ipc'
 union all
select moneda1_nombre moneda1,
       moneda2_nombre moneda2,
       factor_actualizacion ipc
  from av30_general.cambio_moneda
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/ipc.csv' 
  into outfile 'export/sas/ipc.csv' 
fields terminated by ';' 
 lines terminated by '\n';
