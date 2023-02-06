select 'rol',
       'cod_ubicacion'

union all

select * 
  from (
select rol,
       cod_ubicacion
  from avaluo20.ubicacion
 where id_proceso = -1
 order by rol) t

  into outfile 'export/param/ubicacion.csv' 
fields terminated by ';'
 lines terminated by '\n';