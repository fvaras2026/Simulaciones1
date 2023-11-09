select concat(
           pre.rol,
           '15',
           -- TODO: registrar año fin vigencia
           '2023', -- lpad(cast(coalesce(pre.ano_vigencia_hasta, 0) as char), 4, '0'),
           -- TODO: registrar semestre fin vigencia
           '1',
           lpad(coalesce(pre.avaluo_total, 0), 15, 0),
           lpad(coalesce(pre.avaluo_exento, 0), 15, 0),
           case when pre.cod_exencion is null             then '0'
                when pre.avaluo_exento = 0                then '0'
                when pre.cod_exencion = pre.cod_exencion1 then '1'
                when pre.cod_exencion = pre.cod_exencion2 then '2'
                else '3'
           end,
           lpad(cast(coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno, 0) as char), 15, '0'),
           lpad(cast(coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion, 0) as char), 15, '0'),
           -- TODO: registrar periodo ultimo calculo avaluo exento
           '20231',
           lpad(cast(coalesce(pre.avaluo_global, 0) as char), 15, '0'),
           pre.cod_ubicacion
       )
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso s -- proceso avaluo
        on s.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.predio pre -- predio
        on pre.id_proceso = s.id
  join avaluo20.predio prc -- catastro
        on prc.id_proceso = s.id_catastro
       and prc.rol = pre.rol
  left join avaluo20.comuna_grupo_comunal cgc
        on cgc.id_proceso = pre.id_proceso
       and cgc.cod_comuna = pre.cod_comuna
 -- where sco.id = 334
 order by pre.rol
  -- into outfile 'E:/Reavaluo_SNE_2023/simpreeac.txt' 
  into outfile 'export/simpreeac.txt'
fields terminated by '|' 
 lines terminated by '\n';
