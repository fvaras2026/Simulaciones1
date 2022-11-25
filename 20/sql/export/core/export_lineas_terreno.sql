select concat(
           lin.rol,
           'T',
           lpad(cast(lin.num_linea as char), 4, '0'),
           lpad(coalesce(lin.cod_ah, ' '), 6, ' '),
           lpad(cast(round(coalesce(lin.frente, 0) * 100) as char), 6, '0'),
           lpad(cast(round(coalesce(lin.factor_guia_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(lin.factor_corrector_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(lin.superficie, 0) * 100) as char), 12, '0'),
           lpad(cast(coalesce(lin.fondo, 0) as char), 9, '0'),
           lpad(cast(coalesce(lin.avaluo, 0) as char), 9, '0'),
           lpad(cast(round(coalesce(lin.factor_superficie, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_frente_fondo, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_altura, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_excepcion, 1) * 100) as char), 3, '0')
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.linea lin
        on lin.id_proceso = sav.id
       and lin.tipo_terreno = 1
 order by lin.rol,
       lin.num_linea

 -- where sco.id = 334

  into outfile 'export/lineas_terreno.txt' 
fields terminated by ';' 
 lines terminated by '\n';
