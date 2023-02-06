select 'rol'

union all

select * 
  from (
select rol
  from avaluo20.brtmpnosne
 where id_proceso = -1
 order by rol
) t

  into outfile 'export/param/brtmpnosne.csv' 
fields terminated by ';'
 lines terminated by '\n';
