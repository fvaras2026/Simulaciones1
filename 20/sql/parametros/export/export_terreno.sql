select 'cod_comuna',
       'manzana',
       'rol',
       'num_linea',
       'cod_ah',
       'factor_guia_terreno',
       'factor_excepcion',
       'cod_excepcion'

union all

select * 
  from (
select coalesce(cod_comuna, ''),
       coalesce(manzana, ''),
       coalesce(rol, ''),
       coalesce(num_linea, ''),
       coalesce(cod_ah, ''),
       coalesce(factor_guia_terreno, ''),
       coalesce(factor_excepcion, ''),
       coalesce(cod_excepcion, '')
  from avaluo20.datos_linea_terreno
 where id_proceso = -1
 order by cod_comuna,
       manzana,
       rol,
       num_linea) t

  into outfile 'export/param/datos_linea_terreno.csv' 
fields terminated by ';'
 lines terminated by '\n';