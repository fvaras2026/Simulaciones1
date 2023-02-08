select 'cod_clase', 
       'descripcion',
       'tipo',
       'unidad'

union all

select * 
  from (
select cod_clase, 
       coalesce(descripcion, ''),
       tipo,
       unidad
  from avaluo20.clase_definicion
 order by cod_clase) t

  into outfile 'export/general/clase_definicion.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
