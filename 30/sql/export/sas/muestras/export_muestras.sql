select 'rol',
       'cod_dr',
       'dr',
       'cod_comuna',
       'comuna',
       'cod_ah',
       'num_sne',
       'valor_actual',
       'manzana',
       'predio',
       'cod_destino',
       'id_muestra',
       'tipo_muestra',
       'sne',
       'fecha_muestra',
       'valor_muestra'
 union all
select rol,
       cod_dr,
       dr,
       cod_comuna,
       comuna,
       cod_ah,
       num_sne,
       valor_actual,
       coalesce(manzana, ''),
       coalesce(predio, ''),
       coalesce(cod_destino, ''),
       coalesce(id_muestra, ''),
       coalesce(tipo_muestra, ''),
       coalesce(sne, ''),
       coalesce(fecha_muestra, ''),
       coalesce(valor_muestra, '')
  from av30_muestras.muestra_sas
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/muestras/muestras_sne.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
