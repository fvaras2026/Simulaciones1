select 'cod_excepcion', 
       'descripcion',
       'factor'

union all

select * 
  from (
select cod_excepcion, 
       coalesce(descripcion, ''),
       factor
  from avaluo20.caso_excepcional
 order by cod_excepcion) t

  into outfile 'export/general/caso_excepcional.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
