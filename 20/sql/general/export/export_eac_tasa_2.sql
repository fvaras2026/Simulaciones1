select 'eac',
       'cod_comuna',
       'cod_destino',
       'avaluo1',
       'tasa1',
       'avaluo2',
       'tasa2'

union all

select * 
  from (
select eac,
       coalesce(cod_comuna, ''),
       coalesce(cod_destino, ''),
       coalesce(avaluo1, ''),
       coalesce(tasa1, ''),
       coalesce(avaluo2, ''),
       coalesce(tasa2, '')
  from avaluo20.eac_tasa_2
 order by eac,
       cod_comuna,
       cod_destino) t

  into outfile 'export/general/eac_tasa_2.csv' 
fields terminated by ';'
 lines terminated by '\n';
 
