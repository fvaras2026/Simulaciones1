select 'moneda1', 
       'moneda2',
       'factor_actualizacion'

union all

select * 
  from (
select moneda1, 
       moneda2,
       factor_actualizacion
  from avaluo20.cambio_moneda
 order by moneda1, moneda2) t

  into outfile 'export/general/cambio_moneda.csv' 
fields terminated by ';'
 lines terminated by '\n';
 
