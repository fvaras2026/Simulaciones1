select 'id_param',
       'cod_comuna',
       'cod_ah',
       'valor'
 union all
select *
  from (
select v.id_param,
       v.cod_comuna,
       v.cod_ah,
       -- valor
       cast(v.valor as decimal(10, 0)) valor
  from av30_param_terreno.valor_terreno v
  join av30_proceso.proceso s 
        on s.id_param_valor_terreno = v.id_param
       and s.es_final = 1
 order by v.id_param, v.cod_comuna, v.cod_ah) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/varios/valor_terreno.csv' 
fields terminated by '|' 
 lines terminated by '\n';

select 'comuna',
       'area homogenea',
       'valor',
       'superficie minima',
       'superficie maxima'
 union all
select *
  from (
select v.cod_comuna,
       v.cod_ah,
       -- valor
       cast(v.valor as decimal(10, 0)),
       coalesce(v.superficie_minima, ''),
       coalesce(v.superficie_maxima, '')
  from av30_param_terreno.valor_terreno v
 where v.id_param = 583
 order by v.cod_comuna, v.cod_ah) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_2026/param/68/valor_terreno.csv' 
fields terminated by ';' 
 lines terminated by '\n';
