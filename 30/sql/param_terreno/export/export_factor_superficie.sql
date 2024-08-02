select -- 'id_param',
       'cod_comuna',
       'cod_ah',
       'superficie_desde',
       'superficie_hasta',
       'factor'
 union all
select *
  from (
select -- id_param,
       cod_comuna,
       cod_ah,
       superficie_desde,
       coalesce(superficie_hasta, ''),
       coalesce(factor, '')
  from av30_param_terreno.factor_superficie
 where id_param = 20
 order by id_param, cod_comuna, cod_ah, superficie_desde) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/param/factor_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';
