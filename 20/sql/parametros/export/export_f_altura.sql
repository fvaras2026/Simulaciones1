select 'cod_comuna',
       'cod_ah',
       'piso_desde',
       'piso_hasta',
       'factor'

union all

select * 
  from (
select cod_comuna,
       cod_ah,
       piso_desde,
       coalesce(piso_hasta, ''),
       factor
  from avaluo20.factor_altura
 where id_proceso = -1
 order by cod_comuna,
       cod_ah
) t

  into outfile 'export/param/factor_altura.csv' 
fields terminated by ';'
 lines terminated by '\n';
