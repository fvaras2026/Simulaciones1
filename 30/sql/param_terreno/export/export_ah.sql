select 'comuna',
       'ah',
       'superficie_maxima',
       'valor'
 union all
select *
  from (
select cod_comuna,
       cod_ah,
       superficie_maxima,
       valor_pesos 
  from av30_param_terreno.area_homogenea ah 
 where id_proceso = -1
 order by cod_comuna, cod_ah) t
  into outfile 'E:/REAV_SNE_2024/salidas/ah.csv' 
  -- into outfile 'export/sim/brmaecontot.csv' 
fields terminated by ';' 
 lines terminated by '\n';
