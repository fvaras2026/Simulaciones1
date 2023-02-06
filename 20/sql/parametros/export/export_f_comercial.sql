select 'cod_comuna',
       'manzana',
       'rol',
       'num_linea',
       'factor_guia',
       'factor_corrector'

union all

select * 
  from (
select cod_comuna,
       manzana,
       rol,
       num_linea,
       factor_guia,
       factor_corrector
  from avaluo20.factor_comercial
 where id_proceso = -1
 order by cod_comuna,
       manzana,
       rol,
       num_linea) t

  into outfile 'export/param/factor_comercial.csv' 
fields terminated by ';'
 lines terminated by '\n';
