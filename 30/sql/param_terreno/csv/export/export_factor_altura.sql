select 'id_param',
       'cod_comuna',
       'cod_ah',
       'piso_desde',
       'piso_hasta',
       'factor'
 union all
select *
  from (
select f.id_param,
       f.cod_comuna,
       f.cod_ah,
       f.piso_desde,
       coalesce(f.piso_hasta, ''),
       coalesce(f.factor, '')
  from av30_param_terreno.factor_altura f
  join av30_proceso.proceso s 
        on s.id_param_factor_altura = f.id_param
       and s.es_final = 1
 order by f.id_param, f.cod_comuna, f.cod_ah, f.piso_desde) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/factor_altura.csv' 
fields terminated by '|' 
 lines terminated by '\n';
