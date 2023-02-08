select 'cod_destino', 
       'descripcion'

union all

select * 
  from (
select cod_destino, 
       coalesce(descripcion, '')
  from avaluo20.destino
 order by cod_destino) t

  into outfile 'export/general/destino.csv' 
fields terminated by ';' optionally enclosed by '"'
 lines terminated by '\n';
 
