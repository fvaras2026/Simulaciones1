select 'cod_comuna',
       'cod_ah',
       'valor'
 union all
select *
  from (
select cod_comuna,
       cod_ah,
       -- valor
       cast(valor as decimal(10, 0)) valor
  from av30_param_terreno.valor_terreno
 where id_param = 21
 order by cod_comuna, cod_ah) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/param/valor_terreno.csv' 
fields terminated by ';' 
 lines terminated by '\n';
