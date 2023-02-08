select 'cod_grupo_comunal',
       'factor'

union all

select * 
  from (
select cod_grupo_comunal,
       factor
  from avaluo20.grupo_comunal
 where id_proceso = -1
 order by cod_grupo_comunal) t

  into outfile 'export/param/grupo_comunal.csv' 
fields terminated by ';'
 lines terminated by '\n';