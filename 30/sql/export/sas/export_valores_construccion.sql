select 'id_simulacion',
       'clase',
       'calidad',
       'valor_unitario'
 union all
select *
  from (
select v.id_proceso,
       v.cod_clase,
       v.calidad,
       v.valor_pesos
  from avaluo30.v_proceso_export s
  join av30_param_construccion.calidad v
        on v.id_proceso = s.id
 order by v.id_proceso,
       v.cod_clase,
       v.calidad) t
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/valores_construccion.csv' 
  into outfile 'export/sas/valores_construccion.csv' 
fields terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
