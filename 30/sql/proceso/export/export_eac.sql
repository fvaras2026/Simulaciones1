select 'eac',
       'serie',
       'detalle',
       'ano',
       'descripcion',
       'moneda',
       'procesa_solo_sne',
       'max_incremento_cuota_1',
       'max_incremento_cuota_n',
       'eac_negocio'
 union all
select *
  from (
select eac,
       serie,
       coalesce(detalle, ''),
       ano,
       coalesce(descripcion, ''),
       coalesce(moneda, ''),
       coalesce(procesa_solo_sne, ''),
       coalesce(max_incremento_cuota_1, ''),
       coalesce(max_incremento_cuota_n, ''),
       coalesce(eac_negocio, '')
  from av30_proceso.eac
 order by eac, ano) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/eac.csv' 
fields terminated by '|' 
 lines terminated by '\n';
