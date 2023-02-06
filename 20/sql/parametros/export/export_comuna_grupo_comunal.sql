select 'cod_comuna',
       'cod_grupo_comunal'

union all

select * 
  from (
select coalesce(cod_comuna, ''),
       coalesce(cod_grupo_comunal, '')
  from avaluo20.comuna_grupo_comunal
 where id_proceso = -1
 order by cod_comuna,
       cod_grupo_comunal) t

  into outfile 'export/param/comuna_grupo_comunal.csv' 
fields terminated by ';'
 lines terminated by '\n';