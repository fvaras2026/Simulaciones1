select 'eac',
       'eac_base',
       'factor_avaluo_global',
       'procesar'

union all

select * 
  from (
select eac,
       eac_base,
       factor_avaluo_global,
       procesar
  from avaluo20.eac_base
 where id_proceso = -1
 order by eac,
       eac_base) t

  into outfile 'export/param/eac_base.csv' 
fields terminated by ';'
 lines terminated by '\n';