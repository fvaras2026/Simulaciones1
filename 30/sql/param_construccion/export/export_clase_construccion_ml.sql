select 'cod_clase',
       'cod_clase_ml'
 union all
select * from (
select cod_clase,
       cod_clase_ml
  from av30_param_construccion.clase_construccion_ml
 order by 1) t
  into outfile '/Users/Shared/clase_construccion_ml.csv' 
fields terminated by ';' 
 lines terminated by '\n';
