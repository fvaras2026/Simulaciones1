select 'id_proceso',
       'simulacion',
       'rol',
       'rol_cnp',
       'tipo_predio',
       'vigencia_futura',
       'tiene_bien_comun',
       'tipo',
       'num_linea',
       'ano_construccion',
       'cod_comuna',
       'comuna',
       'sector',
       'direccion_regional',
       /*
       'cod_ah_anterior',
       'cod_ah',
       'superficie_maxima_ah',
       */
       'manzana',
       'num_predio',       
       'destino_predio',
       'cod_destino_linea',
       'destino',
       'cod_clase',
       'clase',
       'calidad',
       'superficie',
       'numero_piso',
       -- 'frente_anterior',
       -- 'frente',
       -- 'fondo',
       -- 'factor_frente_fondo_anterior',
       /*
       'factor_superficie_anterior',
       'cod_excepcion_anterior',
       'excepcion_anterior',
       'factor_excepcion_anterior',
       'factor_altura_anterior',
       'factor_comuna_ah_anterior',
       'factor_guia_terreno_anterior',
       'factor_corrector_terreno_anterior',
       */
       'factor_depreciacion_anterior',
       'factor_guia_comercial_anterior',
       'factor_corrector_comercial_anterior',
       'factor_comuna_anterior',
       'factor_otros_anterior',
       'cod_condicion_anterior',
       'factor_condicion_anterior',
       -- 'factor_terreno_utilizado_anterior',
       -- 'factor_frente_fondo',
       /*
       'factor_superficie',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'factor_altura',
       'factor_comuna_ah',
       'factor_guia_terreno',
       'factor_corrector_terreno',
       */
       'factor_depreciacion',
       'factor_guia_comercial',
       'factor_corrector_comercial',
       'factor_comuna',
       'factor_otros',
       'cod_condicion',
       'factor_condicion',
       'factor_rebaja_camino',
       'factor_exencion',
       -- 'factor_terreno_utilizado',
       'avaluo_anterior',
       'valor_unitario',
       'avaluo',
       'ipc_hasta_eac'
 union all
select s.id,
       s.simulacion,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.tipo,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.tiene_bien_comun, ''),
       l.tipo,
       l.num_linea,
       l.ano_construccion,
       p.cod_comuna,
       cmn.nombre as comuna,
       l.sector,
       dre.nombre as direccion_regional,
       /* ojo, si se agregan estas columnas, se echa a perder valor_unitario en algunos casos,
          no entiendo por que...
       coalesce(l.cod_ah, '') cod_ah_anterior,
       coalesce(ls.cod_ah, '') cod_ah,
       coalesce(aho.superficie_maxima, ''),
       */
       p.manzana,
       p.num_predio,
       coalesce(dep.nombre, '') as destino_predio,
       coalesce(l.cod_destino, '') as cod_destino_linea,
       coalesce(del.nombre, '') as destino_linea,
       coalesce(l.cod_clase, ''),
       coalesce(cls.descripcion, '') as clase,
       coalesce(l.calidad, ''),
       coalesce(a.superficie, l.superficie, ''),
       coalesce(l.numero_piso, ''),
       -- coalesce(l.frente, '') frente_anterior,
       -- coalesce(ls.frente, '') frente,
       -- coalesce(l.fondo, ''),
       -- factores lineas terreno anterior
       -- coalesce(lic.factor_frente_fondo, ''),
       /*
       coalesce(l.factor_superficie, ''),
       coalesce(cec.codigo, ''), -- l.cod_excepcion
       coalesce(concat(cec.codigo, ' - ', coalesce(cec.nombre, ' ')), '') as excepcion_anterior,
       coalesce(l.factor_excepcion, ''),
       coalesce(l.factor_altura, ''),
       coalesce(l.factor_comuna, ''),
       coalesce(l.factor_guia_terreno, ''),
       coalesce(l.factor_corrector_terreno, ''),
       */
       -- factores lineas construccion anterior
       coalesce(l.factor_depreciacion, ''),
       coalesce(l.factor_guia_comercial, ''),
       coalesce(l.factor_corrector_comercial, ''),
       coalesce(l.factor_comuna, ''),
       coalesce(l.factor_otros, ''),
       coalesce(l.cod_condicion, ''),
       coalesce(l.factor_condicion, ''),
       -- coalesce(l.factor_terreno_utilizado, ''),
       -- factores lineas terreno
       -- coalesce(lin.factor_frente_fondo, ''),
       /*
       coalesce(lt.factor_superficie, ''),
       coalesce(ls.cod_excepcion, ''),
       coalesce(concat(ls.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(ls.factor_excepcion, ''),
       coalesce(lt.factor_altura, ''),
       coalesce(ls.factor_comuna, ''),
       coalesce(lt.factor_guia_terreno, ''),
       coalesce(lt.factor_corrector_terreno, ''),
       */
       -- factores lineas construccion
       coalesce(lc.factor_depreciacion, ''),
       coalesce(lc.factor_guia_comercial, ''),
       coalesce(lc.factor_corrector_comercial, ''),
       coalesce(lc.factor_comuna, ''),
       coalesce(lc.factor_otros, ''),
       coalesce(l.cod_condicion, ''),
       coalesce(lc.factor_condicion, ''),
       coalesce(frc.factor, ''),
       coalesce(e.factor, ''),
       -- coalesce(lin.factor_terreno_utilizado, ''),
       coalesce(l.avaluo, '') as avaluo_anterior,
       -- coalesce(lc.valor_unitario, lt.valor_unitario, ''),
       case when l.tipo_construccion = 1 then lc.valor_unitario
            when l.tipo_terreno      = 1 then lt.valor_unitario
            else ''
       end as valor_unitario,
       coalesce(a.avaluo, '') as avaluo,
       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac
  from avaluo30.v_proceso_export s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
       -- and p.ano_vigencia_desde < eac.ano
       -- and p.cod_comuna = '01101'
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_catastro.linea l
        on l.id_proceso = s.id_catastro 
       and l.rol = p.rol
  join av30_simulacion.linea ls 
        on ls.id_proceso = s.id_avaluo
       and ls.rol = l.rol 
       and ls.tipo = l.tipo 
       and ls.num_linea = l.num_linea
  join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea
  -- join avaluo20.eac eas -- eac simulado
  --       on eas.eac = lin.eac_base
  join av30_proceso.eac eab -- eac anterior
        on eab.eac = p.eac_base
  left join av30_simulacion.linea_construccion lc
        on l.tipo_construccion = 1 
       and lc.id_proceso = s.id_avaluo
       and lc.rol = l.rol
       and lc.num_linea = l.num_linea
  left join av30_simulacion.linea_terreno lt
        on l.tipo_terreno = 1
       and lt.id_proceso = s.id_avaluo
       and lt.rol = l.rol
       and lt.num_linea = l.num_linea
  left join av30_general.comuna cmn 
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  -- left join av30_general.caso_excepcional cec
  --       on cec.codigo = case when l.cod_excepcion = '00' then ' ' else l.cod_excepcion end
  -- left join av30_general.caso_excepcional cex 
  --       on cex.codigo = ls.cod_excepcion  
  -- left join av30_param_terreno.area_homogenea aho -- deberia ser el area homogenea del catastro!
  --       on aho.id_proceso = s.id_avaluo
  --      and aho.cod_comuna = p.cod_comuna 
  --      and aho.cod_ah = coalesce(ls.cod_ah, l.cod_ah)
  left join av30_general.destino dep 
        on dep.codigo = p.cod_destino
  left join av30_general.destino del 
        on del.codigo = l.cod_destino
  left join av30_param_construccion.clase cls
        on cls.id_proceso = s.id_avaluo
       and cls.cod_clase = l.cod_clase
  left join av30_simulacion.predio_factor frc
        on frc.id_proceso = s.id_avaluo
       and frc.rol = p.rol
       and frc.cod_factor = 'RECAM'
       and l.tipo_terreno = 1
  left join av30_general.exencion e
        on e.codigo = l.cod_exencion
       and (e.exencion_dfl2 = 0 or p.cod_destino = 'H') -- descarta exenciones dfl2 para predios no habitacionales 
/*
  left join avaluo20.cambio_moneda cma -- cambio moneda anterior
        on cma.moneda1 = eaa.moneda
       and cma.moneda2 = pro.moneda
  left join avaluo20.cambio_moneda cms -- cambio moneda simulado
        -- on cms.moneda1 = eas.moneda
        on cms.moneda1 = eac.moneda
       and cms.moneda2 = pro.moneda
*/
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  -- into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/lineas.csv' 
  into outfile 'export/sas/lineas.csv' 
fields -- optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
