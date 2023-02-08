select 'rol_cnp',
       'cod_comuna_cnp',
       'manzana_cnp',
       'num_predio_cnp',
       'rol_actual',
       'cod_comuna_actual',
       'manzana_actual',
       'num_predio_actual'

union all

select * 
  from (
select rol_cnp,
       cod_comuna_cnp,
       manzana_cnp,
       num_predio_cnp,
       rol_actual,
       cod_comuna_actual,
       manzana_actual,
       num_predio_actual
  from avaluo20.rol_cambio_comuna
 order by rol_cnp) t

  into outfile 'export/general/rol_cambio_comuna.csv' 
fields terminated by ';'
 lines terminated by '\n';
 
