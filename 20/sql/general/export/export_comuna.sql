select 'cod_comuna', 
       'descripcion',
       'nombre_comuna'

union all

select * 
  from (
select cod_comuna, 
       nombre_comuna,
       cod_direccion_regional
  from avaluo20.comuna
 order by cod_comuna) t

  into outfile 'export/general/comuna.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
