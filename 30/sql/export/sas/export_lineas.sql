select 'id_proceso',
       'simulacion',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo_predio',
       'ano_vigencia_desde',
       'vigencia_futura',
       'tiene_bien_comun',
       'tipo',
       'num_linea',
       'ano_construccion',
       'cod_comuna',
       'comuna',
       'sector',
       'direccion_regional',
       'cod_ah_anterior',
       'cod_ah',
       /*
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
       'superficie_predio',
       'superficie',
       'numero_piso',
       'factor_superficie_anterior',
       'cod_excepcion_anterior',
       'excepcion_anterior',
       'factor_excepcion_anterior',
       'factor_altura_anterior',
       'factor_comuna_ah_anterior',
       'factor_guia_terreno_anterior',
       'factor_corrector_terreno_anterior',
       'factor_depreciacion_anterior',
       'factor_guia_comercial_anterior',
       'factor_corrector_comercial_anterior',
       'factor_comuna_anterior',
       'factor_otros_anterior',
       'cod_condicion_anterior',
       'factor_condicion_anterior',
       'factor_frente_fondo_anterior',
       -- 'factor_terreno_utilizado_anterior',
       'factor_superficie',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'factor_altura',
       'factor_comuna_ah',
       'factor_guia_terreno',
       'factor_corrector_terreno',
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
       -- datos predio
       'avaluo_predio_anterior',
       'avaluo_predio',
       'cuota_anterior',
       'cuota_comparacion',
       'cuota_sin_alza_gradual',
       'cuota1',
       'ipc_hasta_eac'
 union all
select -- s.id,
       354 as id_simulacion,
       s.simulacion,
       p.rol_actual as rol,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       p.ano_vigencia_desde,
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.tiene_bien_comun, ''),
       l.tipo,
       l.num_linea,
       l.ano_construccion,
       p.cod_comuna,
       cmn.nombre as comuna,
       l.sector,
       dre.nombre as direccion_regional,
       /* ojo, si se agregan las 3 columnas siguientes, se echa a perder valor_unitario en algunos casos,
          no entiendo por que... */
       coalesce(l.cod_ah, '') cod_ah_anterior,
       coalesce(ls.cod_ah, '') cod_ah,
       /* coalesce(aho.superficie_maxima, ''),
       */
       p.manzana,
       p.num_predio,
       coalesce(dep.nombre, '') as destino_predio,
       coalesce(l.cod_destino, '') as cod_destino_linea,
       coalesce(del.nombre, '') as destino_linea,
       coalesce(l.cod_clase, ''),
       coalesce(cls.descripcion, '') as clase,
       coalesce(l.calidad, ''),
       coalesce(p.superficie, ''),
       coalesce(a.superficie, l.superficie, ''),
       coalesce(l.numero_piso, ''),
       coalesce(l.factor_superficie, ''),
       coalesce(cec.codigo, ''), -- l.cod_excepcion
       coalesce(concat(cec.codigo, ' - ', coalesce(cec.nombre, ' ')), '') as excepcion_anterior,
       coalesce(l.factor_excepcion, ''),
       coalesce(l.factor_altura, ''),
       coalesce(l.factor_comuna, ''),
       coalesce(l.factor_guia_terreno, ''),
       coalesce(l.factor_corrector_terreno, ''),
       -- factores lineas construccion anterior
       coalesce(l.factor_depreciacion, ''),
       coalesce(l.factor_guia_comercial, ''),
       coalesce(l.factor_corrector_comercial, ''),
       coalesce(l.factor_comuna, ''),
       coalesce(l.factor_otros, ''),
       coalesce(l.cod_condicion, ''),
       coalesce(l.factor_condicion, ''),
       coalesce(l.factor_frente_fondo, ''),
       -- coalesce(l.factor_terreno_utilizado, ''),
       -- factores lineas terreno
       coalesce(lt.factor_superficie, ''),
       coalesce(ls.cod_excepcion, ''),
       coalesce(concat(ls.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(ls.factor_excepcion, ''),
       coalesce(lt.factor_altura, ''),
       coalesce(ls.factor_comuna, ''),
       coalesce(lt.factor_guia_terreno, ''),
       coalesce(lt.factor_corrector_terreno, ''),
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
       coalesce(a.valor_unitario, '') as valor_unitario,
       coalesce(a.avaluo, '') as avaluo,
       -- datos predio
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo, 0) else 0 end as avaluo_predio_anterior,
       pa.avaluo as avaluo_predio,
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.total else 0 end, '') cuota_anterior,
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end, '') cuota_comparacion,
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_sag_semestral else 0 end, '') cuota_sin_alza_gradual,
       coalesce(cs1.total, '') cuota1,
       coalesce(ipc.factor_actualizacion, 1.0) as ipc_hasta_eac
  from avaluo30.v_proceso_export s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       -- and p.ano_vigencia_desde < eac.ano
       -- and p.cod_comuna = '01101'
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_proceso.eac eab -- eac anterior
        on eab.eac = p.eac_base
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro 
       and l.rol = p.rol
  join av30_simulacion.linea ls 
        on ls.id_proceso = s.id_avaluo
       and ls.rol = l.rol 
       and ls.tipo = l.tipo 
       and ls.num_linea = l.num_linea
  left join av30_simulacion.predio_avaluo pa
        on pa.id_proceso = s.id_avaluo
       and pa.rol = l.rol 
  left join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo
       and a.rol = l.rol 
       and a.tipo = l.tipo 
       and a.num_linea = l.num_linea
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
  left join av30_simulacion.cuota_base cbs
        on cbs.id_proceso = s.id
       and cbs.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
       and coalesce(cs1.es_futuro, 0) = 0
  left join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  left join av30_catastro.cuota c01
        on c01.id_catastro_cuota = cc.id
       and c01.rol = p.rol
       and c01.num_cuota = 1
       and coalesce(cs1.es_futuro, 0) = 0
  left join av30_general.comuna cmn 
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.caso_excepcional cec
        on cec.codigo = case when l.cod_excepcion = '00' then ' ' else l.cod_excepcion end
  left join av30_general.caso_excepcional cex 
        on cex.codigo = ls.cod_excepcion  
  left join av30_general.destino dep 
        on dep.codigo = p.cod_destino
  left join av30_general.destino del 
        on del.codigo = l.cod_destino
  left join av30_param_construccion.clase_construccion cls
        on cls.cod_clase = l.cod_clase
  left join av30_simulacion.predio_factor frc
        on frc.id_proceso = s.id_avaluo
       and frc.rol = p.rol
       and frc.cod_factor = 'RECAM'
       and l.tipo_terreno = 1
  left join av30_general.exencion e
        on e.codigo = l.cod_exencion
       and (e.exencion_dfl2 = 0 or p.cod_destino = 'H') -- descarta exenciones dfl2 para predios no habitacionales 
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/lineas.csv' 
  -- into outfile 'export/sas/lineas.csv' 
fields -- optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
