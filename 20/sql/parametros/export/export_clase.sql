select 'cod_clase',
       'tipo',
       'depreciacion',
       'max_depreciacion',
       'descripcion'

union all

select * 
  from (
select cod_clase,
       tipo,
       depreciacion,
       max_depreciacion,
       coalesce(descripcion, '')
  from avaluo20.clase
 where id_proceso = -1
 order by cod_clase,
       tipo) t

  into outfile 'export/param/clase.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';