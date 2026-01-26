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

select 'rol',
       'contribucion_neta',
       'contribucion_adicional',
       'contribucion_sobretasa'
 union all
select *
  from (
select rol,
       coalesce(contribucion_neta, ''),
       coalesce(contribucion_adicional, ''),
       coalesce(contribucion_sobretasa, '')
  from av30_param_giro.bam
 where id_param = 579
 order by rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/param/68/bam.csv' 
fields terminated by ';' 
 lines terminated by '\n';
