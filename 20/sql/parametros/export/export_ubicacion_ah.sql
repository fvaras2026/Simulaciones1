select 'cod_comuna',
       'cod_ah',
       'cod_ubicacion'

union all

select * 
  from (
select coalesce(cod_comuna, ''),
       coalesce(cod_ah, ''),
       coalesce(cod_ubicacion, '')
  from avaluo20.ubicacion_ah
 where id_proceso = -1
 order by cod_comuna,
       cod_ah) t

  into outfile 'export/param/ubicacion_ah.csv' 
fields terminated by ';'
 lines terminated by '\n';