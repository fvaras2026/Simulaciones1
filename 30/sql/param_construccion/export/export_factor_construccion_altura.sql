select 'clase',
       'calidad',
       'piso_desde',
       'piso_hasta',
       'factor'
 union all
select *
  from (
select cod_clase,
       calidad,
       piso_desde,
       coalesce(piso_hasta, ''),
       factor
  from av30_param_construccion.factor_construccion_altura
 where id_param = 509
 order by cod_clase, calidad) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/param/68/constr_altura.csv' 
fields terminated by ';' 
 lines terminated by '\n';
