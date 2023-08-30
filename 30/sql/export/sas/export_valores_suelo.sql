select 'id_simulacion',
       'comuna',
       'sector', 
       'clase',
       'valor_unitario'
 union all
select *
  from (
select v.id_proceso,
       v.cod_comuna,
       v.sector,
       v.clase,
       v.valor
  from avaluo30.v_proceso_export s
  join av30_param_suelo.valor_suelo v
        on v.id_proceso = s.id
 order by v.id_proceso,
       v.cod_comuna,
       v.sector,
       v.clase) t
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/valores_suelo.csv' 
  into outfile 'export/sas/valores_suelo.csv' 
fields terminated by ';' 
-- escaped by '"' 
lines terminated by '\n';
