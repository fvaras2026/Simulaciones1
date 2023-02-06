select 'rol',
       'contribucion_neta',
       'contribucion_adicional',
       'contribucion_sobretasa'

union all

select * 
  from (
select rol,
       coalesce(contribucion_neta, ''),
       coalesce(contribucion_adicional, ''),
       coalesce(contribucion_sobretasa, '')
  from avaluo20.beneficio_adulto_mayor
 where id_proceso = -1
 order by rol) t

  into outfile 'export/param/beneficio_adulto_mayor.csv' 
fields terminated by ';'
 lines terminated by '\n';