select 'rol',
       'fraccion_dfl2'

union all

select * 
  from (
select rol,
       coalesce(fraccion_dfl2, '')
  from avaluo20.dfl2
 where id_proceso = -1
 order by rol) t

  into outfile 'export/param/dfl2.csv' 
fields terminated by ';'
 lines terminated by '\n';