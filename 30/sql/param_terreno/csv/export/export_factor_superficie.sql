select 'id_param',
       'cod_comuna',
       'cod_ah',
       'superficie_desde',
       'superficie_hasta',
       'factor'
 union all
select *
  from (
select f.id_param,
       f.cod_comuna,
       f.cod_ah,
       f.superficie_desde,
       coalesce(f.superficie_hasta, ''),
       coalesce(f.factor, '')
  from av30_param_terreno.factor_superficie f
  join av30_proceso.proceso s 
        on s.id_param_factor_superficie = f.id_param
       and s.es_final = 1
 order by f.id_param, f.cod_comuna, f.cod_ah, f.superficie_desde) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/factor_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';
