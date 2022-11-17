select concat(
           pre.rol,
           lpad(cast(pre.avaluo_terreno as char), 15, '0'),
           lpad(cast(pre.avaluo_construccion as char), 15, '0'),
           lpad(cast(pre.avaluo_bienes_comunes as char), 15, '0'),
           lpad(cast(pre.avaluo_exento as char), 15, '0'),
           lpad(cast((pre.avaluo_total - pre.avaluo_exento) as char), 15, '0'),
           lpad(cast((100 * coalesce(prc.superficie_terreno, 0)) as char), 12, '0'),
           lpad(cast((100 * coalesce(prc.superficie_construccion, 0)) as char), 12, '0'),
           lpad(cast((100 * coalesce(prc.volumen_construccion, 0)) as char), 12, '0'),
           rpad(substr(prc.direccion, 1, 40), 40, ' '),
           lpad(cast(prc.avaluo_total as char), 15, '0'),
           lpad(cast(coalesce(cnc.cuota2, 0) as char), 13, '0') -- TODO: confirmar y generalizar!
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.comuna cmn
        on cmn.cod_comuna = pre.cod_comuna
  join avaluo20.contribucion cnt -- contribucion
        on cnt.id_proceso = pre.id_proceso
       and cnt.rol = pre.rol
  join avaluo20.contribucion cnc -- contribucion anterior (catastro)
        on cnc.id_proceso = sco.id_catastro
       and cnc.rol = pre.rol
  left join avaluo20.destino dst
        on dst.cod_destino = pre.cod_destino

 -- where sco.id = 334

 where pre.ano_vigencia_desde < eac.ano -- no futuro
    or cnt.es_afecto = 0                -- exento
    or cnt.hay_sobretasa                -- con sobretasa

  into outfile 'export/cartas2.txt' 
fields terminated by ';' 
 lines terminated by '\n';
