select concat(
           l.rol,
           'T',
           lpad(cast(l.num_linea as char), 4, '0'),
           lpad(coalesce(ls.cod_ah, ' '), 6, ' '),
           lpad(cast(round(coalesce(ls.frente, l.frente, 0) * 100) as char), 6, '0'),
           lpad(cast(round(coalesce(t.factor_guia_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(t.factor_corrector_terreno, 1) * 100) as char), 4, '0'),
           lpad(cast(round(coalesce(l.superficie, 0) * 100) as char), 12, '0'),
           lpad(cast(coalesce(l.fondo, 0) as char), 9, '0'),
           lpad(cast(round(coalesce(ipc.factor_actualizacion, 1) * coalesce(a.avaluo, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(t.factor_superficie, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(t.factor_frente_fondo, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(t.factor_altura, 1) * 100) as char), 3, '0'),
           lpad(cast(round(coalesce(t.factor_excepcion, 1) * 100) as char), 3, '0')
       ) data
  from avaluo30.v_ultima_simulacion s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro
       and l.tipo_terreno = 1
       -- para filtrar por comuna
       -- and lin.cod_comuna = '01101'
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = l.rol 
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_terreno t
        on t.id_proceso = s.id_avaluo
       and t.rol = l.rol 
       and t.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac destino a moneda actual
        on ipc.moneda1 = eac.moneda
       and ipc.moneda2 = coalesce(pp.moneda_simulacion, s.moneda_simulacion)
 order by l.rol, l.num_linea
 -- where sco.id = 334
  -- into outfile 'export/BRTMPCARLT.txt' 
  into outfile 'E:/REAV_SNE_2024/core/BRTMPCARLT.txt' 
fields terminated by '|' 
 lines terminated by '\n';