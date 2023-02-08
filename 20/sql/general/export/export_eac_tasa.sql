select 'eac',
       'cod_comuna',
       'cod_destino',
       'desde_avaluo',
       'hasta_avaluo',
       'tasa'

union all

select * 
  from (
select eac,
       coalesce(cod_comuna, ''),
       coalesce(cod_destino, ''),
       coalesce(desde_avaluo, ''),
       coalesce(hasta_avaluo, ''),
       tasa
  from avaluo20.eac_tasa
 order by eac,
       cod_comuna,
       cod_destino,
       desde_avaluo) t

  into outfile 'export/general/eac_tasa.csv' 
fields terminated by ';'
 lines terminated by '\n';
 
