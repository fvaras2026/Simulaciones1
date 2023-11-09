select concat(
           pre.rol,
           coalesce(pre.eac_base, '  '),
           case when lin.tipo_terreno = 1 then 'T'
                when lin.tipo_construccion = 1 then 'C'
                else ' '
           end,
           lpad(lin.num_linea, 4, '0'),
           lpad(coalesce(lin.avaluo, 0), 15, 0),
           case when lin.tipo_construccion = 1 
               then lpad(cast(round(coalesce(lin.factor_depreciacion, 1) * 1000) as char), 4, '0')
               else '0000'
           end,
           case when lin.tipo_terreno = 1 
               then lpad(cast(round(coalesce(lin.factor_guia_terreno, 1) * 100) as char), 4, '0')
               else '0000'
           end,
           case when lin.tipo_terreno = 1 
               then lpad(cast(round(coalesce(lin.factor_corrector_terreno, 1) * 100) as char), 4, '0')
               else '0000'
           end,
           coalesce(lin.cod_ah, '000000'),
           case when lin.tipo_terreno = 1 
               then lpad(cast(round(coalesce(lin.factor_superficie, 1) * 100) as char), 3, '0')
               else '000'
           end, 
           case when lin.tipo_terreno = 1 
               then lpad(cast(round(coalesce(lin.factor_frente_fondo, 1) * 100) as char), 3, '0')
               else '000'
           end, 
           case when lin.tipo_terreno = 1 
               then lpad(cast(round(coalesce(lin.factor_altura, 1) * 100) as char), 3, '0')
               else '000'
           end, 
           case when lin.tipo_terreno = 1 
               then lpad(cast(round(coalesce(lin.factor_excepcion, 1) * 100) as char), 3, '0')
               else '000'
           end, 
           case when lin.tipo_terreno = 1 
               then lpad(coalesce(lin.cod_excepcion, '0'), 2, '0')
               else '00'
           end,
           case when lin.tipo_terreno = 1 
               then lpad(cast(round(coalesce(lin.frente, 0) * 100) as char), 6, '0')
               else '000000'
           end
       ) 
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso s -- proceso avaluo
        on s.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.predio pre
        on pre.id_proceso = s.id
  join avaluo20.linea lin
        on lin.id_proceso = pre.id_proceso
       and lin.rol = pre.rol
 -- where sco.id = 334
 -- where lin.tipo_construccion = 1
 order by 1
 -- limit 10 
  -- into outfile 'E:/Reavaluo_SNE_2023/simlinpre.txt' 
  into outfile 'export/simlinpre.txt' 
fields terminated by '|' 
 lines terminated by '\n';
