select 'es_final',
       'cod_comuna',
       'cod_destino',
       'avaluo1',
       'tasa1',
       'avaluo2',
       'tasa2',
       'descripcion'

union all

select * 
  from (
select es_final,
       coalesce(cod_comuna, ''),
       coalesce(cod_destino, ''),
       avaluo1,
       tasa1,
       coalesce(avaluo2, ''),
       coalesce(tasa2, ''),
       coalesce(descripcion, '')
  from avaluo20.proceso_tasa_2
 where id_proceso = -1
 order by es_final,
       cod_comuna,
       cod_destino) t

  into outfile 'export/param/proceso_tasa_2.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';