select 'cod_condicion', 
       'descripcion',
       'factor'

union all

select * 
  from (
select cod_condicion, 
       coalesce(descripcion, ''),
       factor
  from avaluo20.condicion_linea_construccion
 order by cod_condicion) t

  into outfile 'export/general/condicion_construccion.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
