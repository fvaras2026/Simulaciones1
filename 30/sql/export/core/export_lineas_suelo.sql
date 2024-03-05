select concat(
       p.rol,
       'S',
       lpad(cast(l.num_linea as char), 4, '0'),
       rpad(coalesce(cs.nombre, l.cod_clase, ''), 25, ' '),
       lpad(coalesce(l.sector, ''), 2, '0'),
       lpad(coalesce(l.cod_exencion, ''), 3, '0'),
       rpad(coalesce(ex.nombre, ''), 25, ' '),
       lpad(round(coalesce(ex.factor, 0) * 100), 5, '0'),
       lpad(cast(round(l.superficie * 100) as char),  12, '0')
       )
  from avaluo30.v_ultima_simulacion s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac  eac
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       -- and p.ano_vigencia_desde < eac.ano
       -- para filtrar por comuna
       -- and p.cod_comuna = '01101'
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro 
       and l.rol = p.rol
       and l.tipo_terreno = 1
  left join av30_param_suelo.clase_suelo cs
        on cs.codigo = l.cod_clase
  left join av30_general.exencion ex 
        on ex.codigo = l.cod_exencion 
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = coalesce(pp.moneda_simulacion, s.moneda_simulacion)
 order by 1
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/core/BRTMPCARLS.txt' 
fields terminated by '|' 
 lines terminated by '\n';
