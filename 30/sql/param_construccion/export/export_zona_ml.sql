select 'cod_direccion_regional',
       'cod_comuna',
       'cod_zona_ml'
 union all
select * from (
select cod_direccion_regional,
       cod_comuna,
       cod_zona_ml
  from av30_param_construccion.zona_ml
 order by cod_direccion_regional,
       cod_comuna) t
  into outfile '/Users/Shared/zona_ml.csv' 
fields terminated by ';' 
 lines terminated by '\n';
