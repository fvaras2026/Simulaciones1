select 'eac',
       'cod_comuna',
       'cod_destino',
       'avaluo_desde',
       'avaluo_hasta',
       'tasa'
 union all
select *
  from (
select eac,
       coalesce(cod_comuna, ''),
       coalesce(cod_destino, ''),
       avaluo_desde,
       coalesce(avaluo_hasta, ''),
       tasa
  from av30_proceso.tasa
 order by eac, cod_comuna, cod_destino, avaluo_desde) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/tasa.csv' 
fields terminated by '|' 
 lines terminated by '\n';
