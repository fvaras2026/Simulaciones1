select 'comuna_predio_cnp',
       'manzana_predio_cnp',
       'num_predio_cnp',
       'tipo_linea',
       'num_linea',
       'area_homogenea',
       'frente',
       'coef_guia_terreno',
       'coef_corrector_terreno',
       'superficie',
       'fondo',
       'avaluo',
       'coef_superficie',
       'coef_frente_fondo',
       'coef_altura',
       'coef_caso_excepcional'

 union all

select * from (

select 
           lin.cod_comuna_cnp,
           lin.manzana_cnp,
           lin.num_predio_cnp,
           'T',
           lpad(cast(lin.num_linea as char), 4, '0'),
           lpad(coalesce(lin.cod_ah, ' '), 6, ' '),
           lpad(cast(round(coalesce(lin.frente, 0) * 100) as char), 6, '0'),
           lpad(cast(round(coalesce(lin.factor_guia_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(lin.factor_corrector_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(lin.superficie, 0) * 100) as char), 12, '0'),
           lpad(cast(coalesce(lin.fondo, 0) as char), 9, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(lin.avaluo, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(lin.factor_superficie, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_frente_fondo, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_altura, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_excepcion, 1) * 100) as char), 3, '0')
       
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.linea lin
        on lin.id_proceso = sav.id
       and lin.tipo_terreno = 1

       -- para filtrar por comuna
       -- and lin.cod_comuna = '01101'

  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda

 -- where sco.id = 334
 order by lin.rol,
       lin.num_linea

) t

  into outfile 'export/BRTMPCARLT.csv' 
fields terminated by '|'
 lines terminated by '\n';
