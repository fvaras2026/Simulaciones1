select 'cod_destino',
       'cod_destino_ml'
 union all
select * from (
select cod_destino,
       cod_destino_ml
  from av30_param_construccion.destino_ml
 order by cod_destino) t
  into outfile '/Users/Shared/destino_ml.csv' 
fields terminated by ';' 
 lines terminated by '\n';
