select 'id_param',
       'cod_comuna',
       'sector', 
       'clase',
       'valor'
 union all
select *
  from (
select id_param,
       cod_comuna,
       sector,
       clase,
       valor
  from av30_param_suelo.valor_suelo
 order by id_param, cod_comuna, sector, clase) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/param/valor_suelo.csv' 
fields terminated by '|' 
lines terminated by '\n';
