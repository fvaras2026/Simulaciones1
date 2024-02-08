select concat(
           p.rol,
           eac.eac_negocio,
           eac.ano,
           '1', -- semestre fin vigencia
           lpad(coalesce(a.avaluo, 0), 15, 0),
           lpad(coalesce(e.avaluo_exento, 0), 15, 0),
           case when e.avaluo_exento = t.avaluo_hasta   then '3'
                when ef.cod_exencion is null            then '0'
                when e.avaluo_exento = 0                then '0'
                when ef.cod_exencion = pe1.cod_exencion then '1'
                when ef.cod_exencion = pe2.cod_exencion then '2'
                else '0'
           end,
           lpad(cast(coalesce(a.avaluo_terreno, 0) as char), 15, '0'),
           lpad(cast(coalesce(a.avaluo_construccion, 0) as char), 15, '0'),
           s.moneda_simulacion,
           case when eac.serie = 'A' 
               -- TODO: revisar, tal vez falte actualizar beneficio_casa_patronal por IPC
               then lpad(cast(least(coalesce(pp.beneficio_casa_patronal, s.beneficio_casa_patronal, 0), coalesce(al.avaluo_construccion_patronal, 0)) as char), 8, '0')
               else ''
           end,
           case when eac.serie = 'N'
               then concat(
                        lpad(cast(coalesce(a.avaluo_global, 0) as char), 15, '0'),
                        coalesce(ps.cod_ubicacion, ' '),
                        case when p.tipo = 'PA' then eac.eac_negocio else '00' end
                    )
               else ''
           end
       )
  from avaluo30.v_ultima_simulacion s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  left join av30_param_giro.tasa t
        on t.id_proceso = s.id_avaluo 
       and t.cod_comuna is null 
       and t.cod_destino is null
       and t.tasa = 0
  join av30_catastro.predio p 
        on p.id_proceso = s.id_catastro
  left join av30_catastro.predio_exencion pe1
        on pe1.id_proceso = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_proceso = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = s.id_avaluo
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e 
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = s.id_avaluo
       and ef.rol = p.rol
 order by p.rol
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/simpreeac.txt' 
fields terminated by '|' 
 lines terminated by '\n';
