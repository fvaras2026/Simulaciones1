select 'es_final',
       'cod_comuna',
       'cod_destino',
       'desde_avaluo',
       'hasta_avaluo',
       'tasa',
       'descripcion'

union all

select * 
  from (
select es_final,
       coalesce(cod_comuna, ''),
       coalesce(cod_destino, ''),
       desde_avaluo,
       coalesce(hasta_avaluo, ''),
       tasa,
       coalesce(descripcion, '')
  from avaluo20.proceso_tasa
 where id_proceso = -1
 order by es_final,
       cod_comuna,
       cod_destino,
       desde_avaluo) t

  into outfile 'export/param/proceso_tasa.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';