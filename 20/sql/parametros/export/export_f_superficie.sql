select 'cod_comuna',
       'cod_ah',
       'superficie_desde',
       'superficie_hasta',
       'factor'

union all

select * 
  from (
select cod_comuna,
       cod_ah,
       superficie_desde,
       coalesce(superficie_hasta, ''),
       factor
  from avaluo20.factor_superficie
 where id_proceso = -1
 order by cod_comuna,
       cod_ah) t

  into outfile 'export/param/factor_superficie.csv' 
fields terminated by ';'
 lines terminated by '\n';