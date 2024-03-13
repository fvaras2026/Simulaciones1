select 'id_param',
       'rol',
       'contribucion_neta',
       'contribucion_adicional',
       'contribucion_sobretasa'
 union all
select *
  from (
select id_param,
       rol,
       coalesce(contribucion_neta, ''),
       coalesce(contribucion_adicional, ''),
       coalesce(contribucion_sobretasa, '')
  from av30_param_giro.bam
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/bam.csv' 
fields terminated by '|' 
 lines terminated by '\n';
