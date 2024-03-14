select 'id_param',
       'cod_comuna',
       'cod_ah',
       'piso_desde',
       'piso_hasta',
       'factor'
 union all
select *
  from (
select id_param,
       cod_comuna,
       cod_ah,
       piso_desde,
       coalesce(piso_hasta, ''),
       coalesce(factor, '')
  from av30_param_terreno.factor_altura
 order by id_param, cod_comuna, cod_ah, piso_desde) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_altura.csv' 
fields terminated by '|' 
 lines terminated by '\n';
