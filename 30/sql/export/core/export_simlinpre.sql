select concat(
           p.rol,
           eac.eac_negocio,
           case when l.tipo_terreno = 1 then 'T'
                when l.tipo_construccion = 1 then 'C'
                else ' '
           end,
           lpad(l.num_linea, 4, '0'),
           lpad(coalesce(a.avaluo, 0), 15, 0),
           lpad(cast(case when l.tipo_construccion = 1 then round(coalesce(lc.factor_depreciacion, 1) * 1000) else 0 end as char), 4, '0'),
           case when eac.serie = 'A' 
               then concat(
                        lpad(coalesce(l.sector, '0'), 2, '0'),
                        rpad(case when l.tipo_terreno = 1 then coalesce(l.cod_clase, ' ') else ' ' end, 3, ' ')
                    )
               else ''
           end,
           case when eac.serie = 'N'
               then concat(
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_guia_terreno, 1) * 100) else 0 end as char), 4, '0'),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_corrector_terreno, 1) * 100) else 0 end as char), 4, '0'),
                        lpad(coalesce(ls.cod_ah, ' '), 6, ' '),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_superficie, 1) * 100) else 0 end as char), 3, '0'),
                        case when l.tipo_terreno = 1 then '100' else '000' end, -- factor frente fondo
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_altura, 1) * 100) else 0 end as char), 3, '0'),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(lt.factor_excepcion, 1) * 100) else 0 end as char), 3, '0'),
                        lpad(coalesce(ls.cod_excepcion, '0'), 2, '0'),
                        lpad(cast(case when l.tipo_terreno = 1 then round(coalesce(l.frente, 0) * 100) else 0 end as char), 6, '0')
                    )
               else ''
           end
       )
  from avaluo30.v_ultima_simulacion s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro 
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro 
       and l.rol = p.rol
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea
  left join av30_simulacion.linea_construccion lc 
        on l.tipo_construccion = 1
       and lc.id_proceso = s.id_avaluo 
       and lc.rol = p.rol
       and lc.num_linea = l.num_linea
  left join av30_simulacion.linea_terreno lt
        on l.tipo_terreno = 1
       and lt.id_proceso = s.id_avaluo 
       and lt.rol = p.rol
       and lt.num_linea = l.num_linea
 order by 1
 -- limit 10 
  -- into outfile 'E:/Reavaluo_SNE_2023/simlinpre.txt' 
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sim/simlinpre.txt' 
fields terminated by '|' 
 lines terminated by '\n';
