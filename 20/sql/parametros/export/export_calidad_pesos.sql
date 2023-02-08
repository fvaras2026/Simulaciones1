select 'eac',
       'semestre',
       'cod_clase',
       'calidad',
       'valor_pesos',
       'descripcion'

union all

select * 
  from (
select coalesce(eac, ''),
       coalesce(semestre, ''),
       cod_clase,
       calidad,
       valor_pesos,
       coalesce(descripcion, '')
  from avaluo20.calidad_pesos
 where id_proceso = -1
 order by eac,
       semestre,
       cod_clase,
       calidad) t

  into outfile 'export/param/calidad_pesos.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';