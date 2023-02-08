select 'eac', 
       'serie',
       'ano',
       'descripcion',
       'moneda'

union all

select * 
  from (
select eac, 
       serie,
       ano,
       coalesce(descripcion, ''),
       coalesce(moneda, '')
  from avaluo20.eac
 order by eac) t

  into outfile 'export/general/eac.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
