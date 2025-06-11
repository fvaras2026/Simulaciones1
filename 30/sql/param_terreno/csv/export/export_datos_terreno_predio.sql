select 'id_param',
       'rol',
       'cod_ah',
       'cod_excepcion',
       'factor_excepcion',
       'factor_guia_terreno'
 union all
select *
  from (
select d.id_param,
       d.rol,
       d.cod_ah,
       coalesce(d.cod_excepcion, ''),
       coalesce(d.factor_excepcion, ''),
       coalesce(d.factor_guia_terreno, '')
  from av30_param_terreno.datos_terreno_predio d
  join av30_proceso.proceso s 
        on s.id_param_datos_terreno_predio = d.id_param
       and s.es_final = 1
 order by d.id_param, d.rol) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/datos_terreno_predio.csv' 
fields terminated by '|' 
 lines terminated by '\n';
