SQL_EXPORT_SAS_SIMULACIONES = r'''
select 'id_simulacion',
       'simulacion',
       'eac',
       'nombre_simulacion',
       'avaluo1',
       'tasa1',
       'avaluo2',
       'tasa2',
       'ajuste_terreno',
       'ajuste_construccion',
       'beneficio_casa_patronal',
       'ano_eac',
       'moneda_eac',
       'moneda_simulacion',
       'ipc_eac_simulacion',
       'activo',
       'num_predios',
       'avaluo_vigente',
       'avaluo_simulacion',
       'cuota_comparacion',
       'cuota_1',
       'cuota_2',
       'es_simulacion0',
       'monto_exencion_habitacional',
       'monto_cambio_tasa'
 union all
select *
  from (
select s.id as id_simulacion,
       s.simulacion,
       eac.eac_negocio,
       s.descripcion as nombre_simulacion,
       et.exencion_habitacional avaluo1,
       et.tasa_habitacional_tramo1,
       et.monto_cambio_tasa avaluo2,
       et.tasa_habitacional_tramo2,
       -- coalesce(tnh.tasa, '') tasa_no_habitacional,
       pp.factor_terreno as ajuste_terreno,
       pp.factor_construccion as ajuste_construccion,
       coalesce(pp.beneficio_casa_patronal, '') as beneficio_casa_patronal,
       eac.ano as ano_eac,
       coalesce(ipc_eac_sim.moneda1_nombre, av30_general.nombre_moneda(eac.moneda)) moneda_eac,
       coalesce(ipc_eac_sim.moneda2_nombre, av30_general.nombre_moneda(pp.moneda_simulacion)) moneda_simulacion,
       coalesce(ipc_eac_sim.factor_actualizacion, 1.000000) as ipc_eac_simulacion,
       1 as activo,
       0 as num_predios,
       0 as avaluo_vigente,
       0 as avaluo_simulacion,
       0 as cuota_comparacion,
       0 as cuota_1,
       0 as cuota_2,
       pp.es_simulacion0,
       et.exencion_habitacional monto_exencion_habitacional,
       et.monto_cambio_tasa
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_simulacion.exenciones_y_tasas et
        on et.id_proceso = s.id
  left join av30_general.cambio_moneda ipc_eac_sim
        on ipc_eac_sim.moneda1 = eac.moneda
       and ipc_eac_sim.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
 order by s.simulacion
 ) x
  into outfile '{directorio}/{archivo}' 
fields optionally enclosed by '"' 
terminated by ';' 
lines terminated by '\n'
'''

SQL_EXPORT_SAS_PREDIOS = r'''
select 'id_proceso',
       'simulacion',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'tipo_sne',
       'tipo_camino',
       'distancia_a_camino',
       'rol_padre',
       'num_lineas_terreno',
       'num_lineas_construccion',
       'cod_comuna',
       'comuna',
       'sector',
       'cod_clase',
       'cod_direccion_regional',
       'direccion_regional',
       'anulacion_sobretasa',
       'tipo_abandono',
       'fin_periodo',
       'cod_ah_anterior',
       'cod_ah',
       'factor_altura',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'factor_frente_fondo',
       'factor_superficie',
       'factor_ah',
       'factor_guia_terreno',
       'factor_corrector_terreno',
       'factor_rebaja_camino',
       'valor_unitario_terreno',
       'manzana',
       'num_predio',
       'cod_destino',
       'destino',
       'cod_ubicacion_anterior',
       'cod_ubicacion',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'vigencia_futura',
       -- TODO: agregar piso maximo catastro
       'piso_maximo',
       'cod_exencion',
       'ano_exencion',
       'factor_exencion',
       'tasa_menor_anterior',
       'tasa_mayor_anterior',
       'tasa_menor',
       'tasa_mayor',
       'avaluo_terreno_anterior',
       'avaluo_construccion_anterior',
       'avaluo_total_anterior',
       'avaluo_exento_anterior',
       'ipc_avaluo_exento_anterior',
       'avaluo_terreno',
       'avaluo_construccion_patronal',
       'avaluo_construccion_no_patronal',
       'avaluo_construccion',
       'avaluo_global',
       'factor_avaluo_global',
       'avaluo_partes',
       'avaluo_bienes_comunes',
       'bc1_rol',
       'bc1_factor_prorrateo',
       'bc1_avaluo',
       'bc2_rol',
       'bc2_factor_prorrateo',
       'bc2_avaluo',
       'avaluo_total',
       'avaluo_muestra',
       'avaluo_exento_comuna',
       'avaluo_exento_factor',
       'avaluo_exento_lineas',
       'avaluo_exento_partes',
       'avaluo_exento_destino',
       'avaluo_exento',
       'cuota_neta_anterior',
       'cuota_sobretasa_anterior',
       'cuota_adicional_anterior',
       'cuota_anterior',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_benef_alza_gradual',
       'neta1',
       'adicional1',
       'sobretasa1',
       'cuota1',
       'concepto1',
       'neta2',
       'adicional2',
       'sobretasa2',
       'cuota2',
       'neta3',
       'adicional3',
       'sobretasa3',
       'cuota3',
       'neta4',
       'adicional4',
       'sobretasa4',
       'cuota4',
       'neta5',
       'adicional5',
       'sobretasa5',
       'cuota5',
       'neta6',
       'adicional6',
       'sobretasa6',
       'cuota6',
       'neta7',
       'adicional7',
       'sobretasa7',
       'cuota7',
       'neta8',
       'adicional8',
       'sobretasa8',
       'cuota8',
       'ipc_hasta_eac'
 union all
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       p.rol_actual,
       p.rol_cnp,
       p.eac_base,
       p.tipo,
       -- TODO: usar p.tipo_sne en lugar de '' cuando se tenga disponible en la vista
       '' as tipo_sne, -- coalesce(p.tipo_sne, ''),
       coalesce(tca.nombre, ''),
       coalesce(p.distancia_a_camino, ''),
       coalesce(p.rol_cnp_padre, ''),
       coalesce(pe.num_lineas_terreno, ''),      -- TODO: agregar a av30_result.predio
       coalesce(pe.num_lineas_construccion, ''), -- TODO: agregar a av30_result.predio
       p.cod_comuna_actual,
       cmn.nombre as comuna,
       coalesce(p.sector, ''),
       coalesce(p.cod_clase, ''),
       cmn.cod_direccion_regional,
       dre.nombre as direccion_regional,
       -- TODO: usar p.anulacion_sobretasa en lugar de '' cuando se tenga disponible en la vista
       '' as anulacion_sobretasa, -- coalesce(p.anulacion_sobretasa, ''),
       -- TODO: usar p.tipo_abandono en lugar de '' cuando se tenga disponible en la vista
       0 as tipo_abandono, -- coalesce(p.tipo_abandono, ''),
       -- TODO: usar p.fin_periodo en lugar de '' cuando se tenga disponible en la vista
       '' as fin_periodo, -- coalesce(p.fin_periodo, ''),
       coalesce(p.ah_vigente, '') cod_ah_vigente,
       coalesce(p.ah_simulacion, '') cod_ah,
       coalesce(pse.factor_altura, ''),
       coalesce(lss.cod_excepcion, ''),
       coalesce(concat(lss.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(pse.factor_excepcion, ''),
       coalesce(pse.factor_frente_fondo, ''),
       coalesce(pse.factor_superficie, ''),
       '' as factor_ah,
       coalesce(pse.factor_guia_terreno, ''),
       coalesce(pse.factor_corrector_terreno, ''),
       coalesce(frc.factor, ''), -- factor rebaja camino (aun no cargamos av30_simulacion_ext.predio)
       coalesce(pse.valor_unitario, ''),
       coalesce(p.manzana_actual, ''),
       coalesce(p.num_predio_actual, ''),
       coalesce(p.cod_destino, ''),
       coalesce(d.nombre, '') destino,
       coalesce(p.cod_ubicacion_vigente, '') ubicacion_vigente,
       coalesce(p.cod_ubicacion_simulacion, '') ubicacion_simulacion,
       coalesce(p.superficie, 0),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       -- TODO: agregar piso maximo catastro
       coalesce(p.piso_maximo_calculado, ''),
       coalesce(p.cod_exencion, ''),
       coalesce(p.ano_exencion, ''),
       coalesce(p.factor_exencion, ''),
       -- TODO: ver caso agricola!
       case when p.cod_destino = 'H' then coalesce(tvh1.tasa, 0) else coalesce(tv1.tasa, tv2.tasa, 0) end as tasa_vigente_1,
       case when p.cod_destino = 'H' then coalesce(tvh2.tasa, 0) else coalesce(tv1.tasa, tv2.tasa, 0) end as tasa_vigente_2,
       case when p.cod_destino = 'H' then et.tasa_habitacional_tramo1 else et.tasa_no_habitacional end as tasa_1,
       case when p.cod_destino = 'H' then et.tasa_habitacional_tramo2 else et.tasa_no_habitacional end as tasa_2,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_terreno_vigente, 0) else 0 end avv_terreno,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_construccion_vigente, 0) else 0 end avv_construccion,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_vigente, 0) else 0 end avv_avaluo,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento_vigente, 0) else 0 end avv_exento,
       coalesce(ipc_vigente.factor_actualizacion, 1.0) as ipc_avaluo_exento_vigente,
       p.avaluo_terreno,
       p.avaluo_construccion_patronal,
       p.avaluo_construccion_no_patronal,
       p.avaluo_construccion,
       p.avaluo_global,
       coalesce(p.factor_avaluo_global, ''),
       -- TODO: mejorar avaluo_terreno_hijos, evitar calculos en queries
       p.avaluo_terreno_hijos + p.avaluo_construccion_hijos,
       p.avaluo_bienes_comunes,
       coalesce(p.rol_cnp_bc1, '') as bc1_rol,
       coalesce(p.factor_prorrateo_bc1, 0) as bc1_factor_prorrateo,
       p.avaluo_bc1_total,
       coalesce(p.rol_cnp_bc2, '') as bc2_rol,
       coalesce(p.factor_prorrateo_bc2, 0) as bc2_factor_prorrateo,
       p.avaluo_bc2_total,
       p.avaluo,
       coalesce(p.avaluo_muestra_pesos, ''),
       coalesce(p.avaluo_exento_comuna, ''),
       coalesce(p.avaluo_exento_factor, ''),
       coalesce(p.avaluo_exento_lineas, ''),
       coalesce(p.avaluo_exento_hijos, ''),
       coalesce(p.avaluo_exento_destino, ''),
       coalesce(p.avaluo_exento, ''),
       coalesce(case when coalesce(p.es_futuro, 0) = 0 then p.cuota_neta else 0 end, ''),
       coalesce(case when coalesce(p.es_futuro, 0) = 0 then p.sobretasa else 0 end, ''),
       coalesce(case when coalesce(p.es_futuro, 0) = 0 then p.cuota_adicional else 0 end, ''),
       coalesce(case when coalesce(p.es_futuro, 0) = 0 then p.cuota_total_vigente else 0 end, ''),
       coalesce(case when coalesce(p.es_futuro, 0) = 0 then p.cuota_neta_vigente_sin_beneficios else 0 end, ''),
       coalesce(case when coalesce(p.es_futuro, 0) = 0 then p.cuota_base else 0 end, ''),
       coalesce(case when coalesce(p.es_futuro, 0) = 0 then p.cuota_neta else 0 end, ''),
       coalesce(p.cuota_neta_1, ''),
       coalesce(p.cuota_adicional_1, ''),
       coalesce(p.sobretasa_1, ''),
       coalesce(p.cuota_total_1, ''),
       coalesce(p.concepto_1, ''),
       coalesce(p.cuota_neta_2, ''),
       coalesce(p.cuota_adicional_2, ''),
       coalesce(p.sobretasa_2, ''),
       coalesce(p.cuota_total_2, ''),
       coalesce(p.cuota_neta_3, ''),
       coalesce(p.cuota_adicional_3, ''),
       coalesce(p.sobretasa_3, ''),
       coalesce(p.cuota_total_3, ''),
       coalesce(p.cuota_neta_4, ''),
       coalesce(p.cuota_adicional_4, ''),
       coalesce(p.sobretasa_4, ''),
       coalesce(p.cuota_total_4, ''),
       coalesce(p.cuota_neta_5, ''),
       coalesce(p.cuota_adicional_5, ''),
       coalesce(p.sobretasa_5, ''),
       coalesce(p.cuota_total_5, ''),
       coalesce(p.cuota_neta_6, ''),
       coalesce(p.cuota_adicional_6, ''),
       coalesce(p.sobretasa_6, ''),
       coalesce(p.cuota_total_6, ''),
       coalesce(p.cuota_neta_7, ''),
       coalesce(p.cuota_adicional_7, ''),
       coalesce(p.sobretasa_7, ''),
       coalesce(p.cuota_total_7, ''),
       coalesce(p.cuota_neta_8, ''),
       coalesce(p.cuota_adicional_8, ''),
       coalesce(p.sobretasa_8, ''),
       coalesce(p.cuota_total_8, ''),
       coalesce(ipc_vigente.factor_actualizacion, 1.0) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_result.predio p -- predio catastro
        on p.id_proceso = s.id
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna_actual
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_param_suelo.tipo_camino_map tcm
        on tcm.codigo1 = p.tipo_camino
  left join av30_param_suelo.tipo_camino tca
        on tca.codigo = tcm.codigo2
  -- TODO: agregar num_lineas_terreno, num_lineas_construccion a av30_result.predio
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol_cnp
  left join av30_catastro_ext.predio_terreno prt -- predio catastro, data adicional terreno
        on prt.id_catastro = s.id_catastro
       and prt.rol = p.rol_cnp
  left join av30_simulacion.linea_terreno pse -- linea terreno simulacion, con superficie maxima
        on pse.id_proceso = s.id_avaluo
       and pse.rol = prt.rol_superficie_maxima
       and pse.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.linea lss -- linea simulacion, con superficie maxima
        on lss.id_proceso = s.id_avaluo
       and lss.rol = prt.rol_superficie_maxima
       and lss.tipo_terreno = 1
       and lss.num_linea = prt.num_linea_superficie_maxima
  left join av30_general.caso_excepcional cex
        on cex.codigo = lss.cod_excepcion
  join av30_simulacion.exenciones_y_tasas et
        on et.id_proceso = s.id
  -- TOOO: replicar tasas y montos en av30_proceso.eac, a la manera de exenciones_y_tasas, para no requerir 4 joins
  left join av30_proceso.tasas_eac tv1
        on tv1.eac = p.eac_base
       and tv1.cod_destino = '*'
       and tv1.tasa > 0
       and tv1.avaluo_hasta is not null
  left join av30_proceso.tasas_eac tvh1
        on tvh1.eac = p.eac_base
       and tvh1.cod_destino = 'H'
       and tvh1.tasa > 0
       and tvh1.avaluo_hasta is not null
  left join av30_proceso.tasas_eac tv2
        on tv2.eac = p.eac_base
       and tv2.cod_destino = '*'
       and tv2.tasa > 0
       and tv2.avaluo_hasta is null
  left join av30_proceso.tasas_eac tvh2
        on tvh2.eac = p.eac_base
       and tvh2.cod_destino = 'H'
       and tvh2.tasa > 0
       and tvh2.avaluo_hasta is null
  -- TODO: si factor de distancia a camino depende del predio (y no de la linea), llevarlo a av30_result.predio
  left join av30_simulacion.predio_factor frc
        on frc.id_proceso = s.id_avaluo
       and frc.rol = p.rol_cnp
       and frc.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda ipc_vigente -- cambio moneda desde eac base a eac
        on ipc_vigente.moneda1 = eab.moneda
       -- se usa moneda de la simulacion y no del EAC, puede haber cambiado el semestre
       -- and ipc_vigente.moneda2 = eac.moneda
       and ipc_vigente.moneda2 = pp.moneda_simulacion
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n';
'''

SQL_EXPORT_SAS_LINEAS = r'''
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
       'cod_ah_predio',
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
       'factor_superficie',
       'cod_excepcion',
       'excepcion',
       'factor_excepcion',
       'factor_altura',
       'factor_comuna_ah',
       'factor_guia_terreno',
       'factor_corrector_terreno',
       'factor_depreciacion',
       'factor_pisos',
       'factor_guia_comercial',
       'factor_corrector_comercial',
       'factor_comuna',
       'factor_otros',
       'cod_condicion',
       'factor_condicion',
       'factor_rebaja_camino',
       'factor_exencion',
       'avaluo_anterior',
       'valor_unitario',
       'avaluo',
       'avaluo_predio_anterior',
       'avaluo_predio',
       'cuota_anterior',
       'cuota_comparacion',
       'cuota_sin_alza_gradual',
       'cuota1',
       'ipc_hasta_eac'
 union all
select s.id as id_simulacion,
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
       coalesce(l.cod_ah, '') cod_ah_anterior,
       coalesce(ls.cod_ah, '') cod_ah,
       coalesce(lss.cod_ah, '') cod_ah_predio,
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
       coalesce(lc.factor_construccion_altura, ''),
       coalesce(lc.factor_guia_comercial, ''),
       coalesce(lc.factor_corrector_comercial, ''),
       coalesce(lc.factor_grupo_comunal, ''),
       coalesce(lc.factor_otros, ''),
       coalesce(l.cod_condicion, ''),
       coalesce(lc.factor_condicion, ''),
       coalesce(frc.factor, ''),
       coalesce(e.factor, ''),
       round(coalesce(l.avaluo, 0) * coalesce(ipc.factor_actualizacion, 1.0)) as avaluo_anterior,
       coalesce(a.valor_unitario, '') as valor_unitario,
       coalesce(a.avaluo, '') as avaluo,
       -- datos predio
       case when p.ano_vigencia_desde <= eac.ano 
           then round(coalesce(p.avaluo, 0) * coalesce(ipc.factor_actualizacion, 1.0))
           else 0 
       end as avaluo_predio_anterior,
       pa.avaluo as avaluo_predio,
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.total else 0 end, '') cuota_anterior,
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end, '') cuota_comparacion,
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cs.cuota_semestral else 0 end, '') cuota_sin_alza_gradual,
       coalesce(cs1.total, '') cuota1,
       coalesce(ipc.factor_actualizacion, 1.0) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac eac 
        on eac.eac = s.eac
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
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
  left join av30_catastro_ext.predio_terreno prt -- predio catastro, data adicional terreno
        on prt.id_catastro = s.id_catastro
       and prt.rol = p.rol
  left join av30_simulacion.linea lss -- linea simulacion, con superficie maxima
        on lss.id_proceso = s.id_avaluo
       and lss.rol = prt.rol_superficie_maxima
       and lss.tipo_terreno = 1
       and lss.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.cuota_base cbs
        on cbs.id_proceso = s.id
       and cbs.rol = p.rol
  left join av30_simulacion.cuota_sag cs
        on cs.id_proceso = s.id
       and cs.rol = p.rol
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
  -- left join av30_general.exencion e
  left join av30_param_predio.exencion e
        on e.id_param = s.id_param_exencion
       and e.tipo = 'P' 
       and e.codigo = l.cod_exencion
       and (e.exencion_dfl2 = 0 or p.cod_destino = 'H') -- descarta exenciones dfl2 para predios no habitacionales 
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n';
'''
