select 'rol',
       'num_linea',
       'frente'

union all

select * 
  from (
select rol,
       num_linea,
       frente
  from avaluo20.frente
 where id_proceso = -1
 order by rol,
       num_linea) t

  into outfile 'export/param/frente.csv' 
fields terminated by ';'
 lines terminated by '\n';