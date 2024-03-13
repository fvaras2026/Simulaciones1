select 'id_param',
       'eac_base',
       'factor_avaluo_global'
 union all
select *
  from (
select id_param,
       eac_base,
       factor_avaluo_global
  from av30_proceso.factor_avaluo_global
 order by id_param, eac_base) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/factor_avaluo_global.csv' 
fields terminated by '|' 
 lines terminated by '\n';
