select 'comuna',
       'sector', 
       'clase',
       'valor'
 union all
select *
  from (
select v.cod_comuna,
       v.sector,
       v.clase,
       v.valor
  from av30_param_suelo.valor_suelo v
 where v.id_proceso = -1
 order by 
       v.cod_comuna,
       v.sector,
       v.clase) t
  into outfile 'E:/REAV_SNE_2024/param/valores_suelo.csv' 
fields terminated by ';' 
lines terminated by '\n';
