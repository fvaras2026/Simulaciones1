select concat(
           pre.rol,
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion, 0)) as char), 15, '0'),
           -- lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_bc_prorrateado_1, 0)) as char), 15, '0'),
           -- lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_bc_prorrateado_2, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_bienes_comunes, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * coalesce(pre.avaluo_exento, 0)) as char), 15, '0'),
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * (coalesce(pre.avaluo_total, 0) - coalesce(pre.avaluo_exento, 0))) as char), 15, '0'),
           lpad(cast((100 * coalesce(prc.superficie_terreno, 0)) as char), 12, '0'),
           lpad(cast((100 * coalesce(prc.superficie_construccion, 0)) as char), 12, '0'),
           lpad(cast((100 * coalesce(prc.volumen_construccion, 0)) as char), 12, '0'),
           rpad(substr(prc.direccion, 1, 40), 40, ' '),
           -- ojo, falta el factor del avaluo vigente!
           lpad(cast(round(coalesce(cam.factor_actualizacion, 1) * prc.avaluo_total) as char), 15, '0'),
           lpad(cast(coalesce(cnc.cuota2, 0) as char), 13, '0'), -- TODO: confirmar y generalizar!
           case when pre.tipo_sne = 'PA' then '2' -- propiedad abandonada
                when pre.tipo_sne = 'PL' then '3' -- pozo lastrero
                else                          '1' -- SNE
           end 
       ) data
  from avaluo20.v_ultima_simulacion sco
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       -- and pre.ano_vigencia_desde < eac.ano

       -- para filtrar por comuna
       -- and pre.cod_comuna = '01101'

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
        
  left join cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sav.moneda

 -- where pre.rol in ('053030033300036', '053030029900029', '053030096500128')

 -- where sco.id = 334

 -- where pre.ano_vigencia_desde < eac.ano -- no futuro
 --    or cnt.es_afecto = 0                -- exento
 --    or cnt.tiene_sobretasa              -- con sobretasa

  into outfile 'export/BRTMPCARE2.txt' 
fields terminated by ';' 
 lines terminated by '\n';
