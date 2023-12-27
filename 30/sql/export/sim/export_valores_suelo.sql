select 'comuna',
       'sector', 
       'clase',
       'valor_unitario'
 union all
select *
  from (
select v.cod_comuna,
       v.sector,
       v.clase,
       v.valor
  from avaluo30.v_ultima_simulacion s
  join av30_param_suelo.valor_suelo v
        on v.id_proceso = s.id
 order by 
       v.cod_comuna,
       v.sector,
       v.clase) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/valores_suelo.csv' 
fields terminated by ';' 
lines terminated by '\n';
