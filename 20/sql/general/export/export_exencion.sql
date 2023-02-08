select 'cod_exencion',
       'descripcion',
       'factor',
       'exencion_dfl2'

union all

select * 
  from (
select cod_exencion,
       coalesce(descripcion, ''),
       factor,
       exencion_dfl2
  from avaluo20.exencion
 order by cod_exencion) t

  into outfile 'export/general/exencion.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
