select 'cod_clase',
       'calidad',
       'valor_uf',
       'descripcion'

union all

select * 
  from (
select cod_clase,
       calidad,
       valor_uf,
       coalesce(descripcion, '')
  from avaluo20.calidad
 where id_proceso = -1
 order by cod_clase,
       calidad) t

  into outfile 'export/param/calidad.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';