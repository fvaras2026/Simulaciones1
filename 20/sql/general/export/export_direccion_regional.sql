select 'cod_direccion_regional', 
       'nombre_direccion_regional',
       'orden'

union all

select * 
  from (
select cod_direccion_regional, 
       nombre_direccion_regional,
       orden
  from avaluo20.direccion_regional
 order by cod_direccion_regional) t

  into outfile 'export/general/direccion_regional.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
