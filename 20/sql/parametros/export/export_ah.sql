select 'cod_comuna',
       'cod_ah',
       'nombre_ah',
       'factor',
       'superficie_maxima',
       'valor_uf'

union all

select * 
  from (
select cod_comuna,
       cod_ah,
       nombre_ah,
       factor,
       superficie_maxima,
       valor_uf
  from avaluo20.area_homogenea
 where id_proceso = -1
 order by cod_comuna,
       cod_ah
) t

  into outfile 'export/param/area_homogenea.csv' 
fields terminated by ';'
 lines terminated by '\n';
