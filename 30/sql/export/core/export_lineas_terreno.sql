@ -0,0 +1,36 @@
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
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(lin.avaluo, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(lin.factor_superficie, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_frente_fondo, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_altura, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(lin.factor_excepcion, 1) * 100) as char), 3, '0')
       ) data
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
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda
 order by lin.rol,
       lin.num_linea
 -- where sco.id = 334
  -- into outfile 'E:/Reavaluo_SNE_2023/BRTMPCARLT.txt' 
  into outfile 'export/BRTMPCARLT.txt' 
fields terminated by ';' 
 lines terminated by '\n';