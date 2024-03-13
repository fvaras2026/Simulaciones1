select 'serie',
       'es_futuro',
       'es_afecto_vigente',
       'es_afecto_simulacion',
       'alza_gradual_simulacion',
       'tipo_carta'
 union all
select *
  from (
select serie,
       es_futuro,
       coalesce(es_afecto_vigente, ''),
       coalesce(es_afecto_simulacion, ''),
       coalesce(alza_gradual_simulacion, ''),
       tipo_carta
  from av30_general.tipo_carta
 order by serie,
       es_futuro,
       es_afecto_vigente,
       es_afecto_simulacion,
       alza_gradual_simulacion) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/tipo_carta.csv' 
fields terminated by '|' 
 lines terminated by '\n';
