select 'id_param',
       'cod_comuna',
       'cod_ah',
       'valor'
 union all
select *
  from (
select id_param,
       cod_comuna,
       cod_ah,
       valor
  from av30_param_terreno.valor_terreno
 order by id_param, cod_comuna, cod_ah) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/valor_terreno.csv' 
fields terminated by '|' 
 lines terminated by '\n';
