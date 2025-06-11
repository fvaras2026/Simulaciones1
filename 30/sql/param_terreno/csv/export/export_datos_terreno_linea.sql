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
select d.id_param,
       d.rol,
       d.num_linea,
       d.cod_ah,
       coalesce(substr(d.cod_excepcion, 1, 2), ''), -- en algun momento se leyo fin de linea
       coalesce(d.factor_excepcion, ''),
       coalesce(d.factor_guia_terreno, '')
  from av30_param_terreno.datos_terreno_linea d
  join av30_proceso.proceso s 
        on s.id_param_datos_terreno_linea = d.id_param
       and s.es_final = 1
 order by d.id_param, d.rol, d.num_linea) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/datos_terreno_linea.csv' 
fields terminated by '|' 
 lines terminated by '\n';
