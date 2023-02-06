select 'cod_comuna',
       'piso'

union all

select * 
  from (
select coalesce(cod_comuna, ''),
       coalesce(piso, '')
  from avaluo20.piso_comuna
 where id_proceso = -1
 order by cod_comuna) t

  into outfile 'export/param/piso_comuna.csv' 
fields terminated by ';'
 lines terminated by '\n';