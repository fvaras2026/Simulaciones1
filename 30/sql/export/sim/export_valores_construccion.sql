select 'clase',
       'calidad',
       'valor_unitario'
 union all
select *
  from (
select v.cod_clase,
       v.calidad,
       v.valor_pesos
  from avaluo30.v_ultima_simulacion s
  join av30_param_construccion.calidad v
        on v.id_proceso = s.id
 order by 
       v.cod_clase,
       v.calidad) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/valores_construccion.csv' 
fields terminated by ';' 
lines terminated by '\n';
