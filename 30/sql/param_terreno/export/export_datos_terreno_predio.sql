select 'id_param',
       'rol',
       'cod_ah',
       'cod_excepcion',
       'factor_excepcion',
       'factor_guia_terreno'
 union all
select *
  from (
select id_param,
       rol,
       cod_ah,
       coalesce(cod_excepcion, ''),
       coalesce(factor_excepcion, ''),
       coalesce(factor_guia_terreno, '')
  from av30_param_terreno.datos_terreno_predio
 order by id_param, rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/datos_terreno_predio.csv' 
fields terminated by '|' 
 lines terminated by '\n';
