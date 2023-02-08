select 'eac'

union all

select * 
  from (
select eac
  from avaluo20.eac_operacion
 order by eac) t

  into outfile 'export/general/eac_operacion.csv' 
fields terminated by ';'
 lines terminated by '\n';
