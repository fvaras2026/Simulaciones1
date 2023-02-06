select 'rol'

union all

select * 
  from (
select rol
  from avaluo20.brsimsobretasa
 where id_proceso = -1
 order by rol
) t

  into outfile 'export/param/brsimsobretasa.csv' 
fields terminated by ';'
 lines terminated by '\n';
