select 'id_param',
       'rol',
       'num_linea',
       'cod_ah',
       'cod_excepcion',
       'factor_excepcion',
       'factor_guia_terreno'
 union all
select *
  from (
select id_param,
       rol,
       num_linea,
       cod_ah,
       coalesce(substr(cod_excepcion, 1, 2), ''), -- en algun momento se leyo fin de linea
       coalesce(factor_excepcion, ''),
       coalesce(factor_guia_terreno, '')
  from av30_param_terreno.datos_terreno_linea
 order by id_param, rol, num_linea) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/datos_terreno_linea.csv' 
fields terminated by '|' 
 lines terminated by '\n';
