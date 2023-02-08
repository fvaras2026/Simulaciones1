select 'inicio_cuo',
       'fin_cuo',
       'factor'

union all

select * 
  from (
select inicio_cuo,
       coalesce(fin_cuo, ''),
       factor
  from avaluo20.factor_frente_fondo
 where id_proceso = -1
 order by inicio_cuo) t

  into outfile 'export/param/factor_frente_fondo.csv' 
fields terminated by ';'
 lines terminated by '\n';
