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
       'es_simulacion0'
 union all
select *
  from (
select s.id as id_simulacion,
       s.simulacion,
       eac.eac_negocio,
       s.descripcion as nombre_simulacion,
       coalesce(th1.avaluo_desde, '') monto_exencion_habitacional,
       coalesce(th1.tasa, '') tasa_tramo1,
       coalesce(th2.avaluo_desde, '') monto_cambio_tasa,
       coalesce(th2.tasa, '') tasa_tramo2,
       -- coalesce(tnh.tasa, '') tasa_no_habitacional,
       pp.factor_terreno as ajuste_terreno,
       pp.factor_construccion as ajuste_construccion,
       -- TODO: revisar actualizacion beneficio casa patronal!
       coalesce(round(pp.beneficio_casa_patronal * coalesce(ipc_benef_c_p.factor_actualizacion, 1)), '') as beneficio_casa_patronal,
       eac.ano as ano_eac,
       coalesce(ipc_eac_sim.moneda1_nombre, av30_general.nombre_moneda(eac.moneda)) moneda_eac,
       coalesce(ipc_eac_sim.moneda2_nombre, av30_general.nombre_moneda(pp.moneda_simulacion)) moneda_simulacion,
       coalesce(ipc_eac_sim.factor_actualizacion, 1.000000) as ipc_eac_simulacion,
       1 as activo,
       t.num_predios,
       t.avaluo_vigente,
       t.avaluo_simulacion,
       t.cuota_comparacion,
       t.cuota_1,
       t.cuota_2,
       pp.es_simulacion0
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  left join av30_param_giro.tasas th1
        on th1.id_param = s.id_param_tasa
       and th1.cod_destino = 'H'
       and th1.tasa > 0
       and th1.avaluo_hasta is not null
  left join av30_param_giro.tasas th2
        on th2.id_param = s.id_param_tasa
       and th2.cod_destino = 'H'
       and th2.tasa > 0
       and th2.avaluo_hasta is null
  left join av30_param_giro.tasas tnh
        on tnh.id_param = s.id_param_tasa
       and tnh.cod_destino = '*'
  left join av30_general.cambio_moneda ipc_eac_sim
        on ipc_eac_sim.moneda1 = eac.moneda
       and ipc_eac_sim.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc_benef_c_p
        on ipc_benef_c_p.moneda1 = pp.moneda_beneficio_casa_patronal
       and ipc_benef_c_p.moneda2 = pp.moneda_simulacion
  join (select s.id as id_simulacion,
               count(*) num_predios,
               sum(round(coalesce(ipc_sim.factor_actualizacion, 1) * round(coalesce(ipc_cat.factor_actualizacion, 1) * p.avaluo))) avaluo_vigente,
               sum(round(coalesce(ipc_sim.factor_actualizacion, 1) * a.avaluo)) avaluo_simulacion,
               sum(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end) cuota_comparacion,
               sum(case when coalesce(cs1.es_futuro, 0) = 0 then cs1.total else 0 end) cuota_1,
               sum(case when coalesce(cs2.es_futuro, 0) = 0 then cs2.total else 0 end) cuota_2
          from av30_proceso.proceso s
          join av30_proceso.eac eac
                on eac.eac = s.eac
          join av30_proceso.param_proceso pp
                on pp.id = s.id_param_proceso
          join av30_catastro.predio p
                on p.id_catastro = s.id_catastro
               and p.ano_vigencia_desde < eac.ano -- vigente (no futuro)
               and p.tipo not in ('PA', 'BC') 
               -- and p.cod_comuna = '15108'
          join av30_proceso.eac eab -- eac base (origen)
                on eab.eac = p.eac_base
          join av30_simulacion.predio_avaluo a
                on a.id_proceso = s.id_avaluo
               and a.rol = p.rol
          left join av30_simulacion.cuota_base cbs
                on cbs.id_proceso = s.id
               and cbs.rol = p.rol
          left join av30_simulacion.cuota_semestral cs1
                on cs1.id_proceso = s.id
               and cs1.rol = p.rol
               and cs1.cuota = 1
               and coalesce(cs1.es_futuro, 0) = 0
          left join av30_simulacion.cuota_semestral cs2
                on cs2.id_proceso = s.id
               and cs2.rol = p.rol
               and cs2.cuota = 2
               and coalesce(cs2.es_futuro, 0) = 0
          left join av30_general.cambio_moneda ipc_cat -- cambio moneda desde eac base a eac
                on ipc_cat.moneda1 = eab.moneda
               and ipc_cat.moneda2 = eac.moneda
          left join av30_general.cambio_moneda ipc_sim
                on ipc_sim.moneda1 = eac.moneda
               and ipc_sim.moneda2 = pp.moneda_simulacion
        where s.eac = {eac}
          and s.simulacion in {simulaciones}
        group by 1) t
        on t.id_simulacion = s.id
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
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       coalesce(tca.nombre, ''),
       coalesce(p.distancia_a_camino, ''),
       coalesce(p.rol_padre, ''),
       coalesce(pe.num_lineas_terreno, ''),
       coalesce(pe.num_lineas_construccion, ''),
       p.cod_comuna,
       cmn.nombre as comuna,
       coalesce(pe.sector, ''),
       coalesce(pe.cod_clase, ''),
       cmn.cod_direccion_regional,
       dre.nombre as direccion_regional,
       coalesce(p.anulacion_sobretasa, ''),
       coalesce(p.tipo_abandono, ''),
       coalesce(p.fin_periodo, ''),
       coalesce(pet.cod_ah, '') cod_ah_anterior,
       coalesce(lss.cod_ah, '') cod_ah,
       coalesce(pse.factor_altura, ''),
       coalesce(lss.cod_excepcion, ''),
       coalesce(concat(lss.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(pse.factor_excepcion, ''),
       coalesce(pse.factor_frente_fondo, ''),
       coalesce(pse.factor_superficie, ''),
       coalesce(pse.factor_ah, ''),
       coalesce(pse.factor_guia_terreno, ''),
       coalesce(pse.factor_corrector_terreno, ''),
       coalesce(frc.factor, ''), -- factor rebaja camino (aun no cargamos av30_simulacion_ext.predio)
       coalesce(pse.valor_unitario, ''),
       coalesce(p.manzana, ''),
       coalesce(p.num_predio, ''),
       coalesce(p.cod_destino, ''),
       coalesce(d.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion_anterior,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, 0),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       -- TODO: usar parametro param_proceso.calcula_piso_maximo para ver de donde obtener el piso maximo
       -- coalesce(p.piso_maximo, ''),
       coalesce(pm.piso_maximo, ''),
       coalesce(ef.cod_exencion, ''),
       coalesce(ef.ano_exencion, ''),
       coalesce(ef.factor_exencion, ''),
       case when p.cod_destino = 'H' then tvh1.tasa else tv1.tasa end as tasa_vigente_1,
       case when p.cod_destino = 'H' then tvh2.tasa else tv2.tasa end as tasa_vigente_2,
       case when p.cod_destino = 'H' then  th1.tasa else  t1.tasa end as tasa_1,
       case when p.cod_destino = 'H' then  th2.tasa else  t2.tasa end as tasa_2,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_terreno, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_construccion, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento_dw, 0) else 0 end,
       case when p.moneda_avaluo_exento_dw = eac.moneda then 1.0 else coalesce(ipc_av_ex_vigente.factor_actualizacion, '') end as ipc_avaluo_exento_anterior,
       coalesce(a.avaluo_terreno, ''),
       coalesce(al.avaluo_construccion_patronal, ''),
       coalesce(al.avaluo_construccion_no_patronal, ''),
       coalesce(a.avaluo_construccion, ''),
       coalesce(a.avaluo_global, ''),
       coalesce(a.factor_avaluo_global, ''),
       coalesce(a.avaluo_partes, ''),
       coalesce(a.avaluo_bienes_comunes, ''),
       coalesce(bc1.rol_bien_comun, '') as bc1_rol,
       coalesce(bc1.factor_prorrateo, 0) as bc1_factor_prorrateo,
       coalesce(round(bc1.factor_prorrateo * b1a.avaluo), 0) as bc1_avaluo,
       coalesce(bc2.rol_bien_comun, '') as bc2_rol,
       coalesce(bc2.factor_prorrateo, 0) as bc2_factor_prorrateo,
       coalesce(round(bc2.factor_prorrateo * b2a.avaluo), 0) as bc2_avaluo,
       coalesce(a.avaluo, ''),
       coalesce(mu.valor, ''),
       coalesce(e.avaluo_exento_comuna, ''),
       coalesce(e.avaluo_exento_factor, ''),
       coalesce(e.avaluo_exento_linea, ''),
       coalesce(e.avaluo_exento_partes, ''),
       coalesce(e.avaluo_exento_destino, ''),
       coalesce(e.avaluo_exento, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.neta else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.sobretasa else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.adicional else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.total else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_base else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cs.cuota_semestral else 0 end, ''),
       coalesce(cs1.neta, ''),
       coalesce(cs1.adicional, ''),
       coalesce(cs1.sobretasa, ''),
       coalesce(cs1.total, ''),
       coalesce(cs1.concepto, ''),
       coalesce(cs2.neta, ''),
       coalesce(cs2.adicional, ''),
       coalesce(cs2.sobretasa, ''),
       coalesce(cs2.total, ''),
       coalesce(cs3.neta, ''),
       coalesce(cs3.adicional, ''),
       coalesce(cs3.sobretasa, ''),
       coalesce(cs3.total, ''),
       coalesce(cs4.neta, ''),
       coalesce(cs4.adicional, ''),
       coalesce(cs4.sobretasa, ''),
       coalesce(cs4.total, ''),
       coalesce(cs5.neta, ''),
       coalesce(cs5.adicional, ''),
       coalesce(cs5.sobretasa, ''),
       coalesce(cs5.total, ''),
       coalesce(cs6.neta, ''),
       coalesce(cs6.adicional, ''),
       coalesce(cs6.sobretasa, ''),
       coalesce(cs6.total, ''),
       coalesce(cs7.neta, ''),
       coalesce(cs7.adicional, ''),
       coalesce(cs7.sobretasa, ''),
       coalesce(cs7.total, ''),
       coalesce(cs8.neta, ''),
       coalesce(cs8.adicional, ''),
       coalesce(cs8.sobretasa, ''),
       coalesce(cs8.total, ''),
       coalesce(ipc_vigente.factor_actualizacion, 1.0) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  left join av30_catastro_ext.piso_maximo pm
        on pm.id_catastro = s.id_catastro
       and pm.rol = p.rol 
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  left join av30_muestras.muestra mu
        on mu.rol = p.rol
  left join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_param_suelo.tipo_camino_map tcm
        on tcm.codigo1 = p.tipo_camino
  left join av30_param_suelo.tipo_camino tca
        on tca.codigo = tcm.codigo2
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro_ext.predio_terreno prt -- predio catastro, data adicional terreno
        on prt.id_catastro = s.id_catastro
       and prt.rol = p.rol
  left join av30_catastro.linea pet -- linea catastro, con superficie maxima
        on pet.id_catastro = s.id_catastro
       and pet.rol = prt.rol_superficie_maxima
       and pet.tipo_terreno = 1
       and pet.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.linea_terreno pse -- linea terreno simulacion, con superficie maxima
        on pse.id_proceso = ps.id_proceso
       and pse.rol = prt.rol_superficie_maxima
       and pse.num_linea = prt.num_linea_superficie_maxima
  left join av30_simulacion.linea lss -- linea simulacion, con superficie maxima
        on lss.id_proceso = ps.id_proceso
       and lss.rol = prt.rol_superficie_maxima
       and lss.tipo_terreno = 1
       and lss.num_linea = prt.num_linea_superficie_maxima
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0'  -- TODO: reponer pe.cod_excepcion en lugar de 0
  left join av30_catastro.bien_comun bc1
        on bc1.id_catastro = s.id_catastro
       and bc1.rol_predio = p.rol
  left join av30_catastro.predio b1
        on b1.id_catastro = s.id_catastro
       and b1.rol = bc1.rol_bien_comun
       and b1.tipo = 'BC'
  left join av30_simulacion.predio_avaluo b1a
        on b1a.id_proceso = s.id_avaluo
       and b1a.rol = bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc1p
        on bc1p.id_catastro = s.id_catastro
       and bc1p.rol_predio = p.rol
       and bc1p.rol_bien_comun < bc1.rol_bien_comun
  left join av30_catastro.bien_comun bc2
        on bc2.id_catastro = s.id_catastro
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join av30_catastro.predio b2
        on b2.id_catastro = s.id_catastro
       and b2.rol = bc2.rol_bien_comun
       and b2.tipo = 'BC'
  left join av30_simulacion.predio_avaluo b2a
        on b2a.id_proceso = s.id_avaluo
       and b2a.rol = bc2.rol_bien_comun
  left join av30_catastro.bien_comun bc2p
        on bc2p.id_catastro = s.id_catastro
       and bc2p.rol_predio = p.rol
       and bc2p.rol_bien_comun <> bc1.rol_bien_comun
       and bc2p.rol_bien_comun < bc2.rol_bien_comun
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
  left join av30_param_giro.tasas t1
        on t1.id_param = s.id_param_tasa
       and t1.cod_destino = '*'
       and t1.tasa > 0
       and t1.avaluo_hasta is not null
  left join av30_param_giro.tasas th1
        on th1.id_param = s.id_param_tasa
       and th1.cod_destino = 'H'
       and th1.tasa > 0
       and th1.avaluo_hasta is not null
  left join av30_param_giro.tasas th2
        on th2.id_param = s.id_param_tasa
       and th2.cod_destino = 'H'
       and th2.tasa > 0
       and th2.avaluo_hasta is null
  left join av30_param_giro.tasas t2
        on t2.id_param = s.id_param_tasa
       and t2.cod_destino = '*'
       and t2.tasa > 0
       and t2.avaluo_hasta is null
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
  left join av30_simulacion.cuota_semestral cs2
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
       and cs2.cuota = 2
       and coalesce(cs2.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs3
        on cs3.id_proceso = s.id
       and cs3.rol = p.rol
       and cs3.cuota = 3
       and coalesce(cs3.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs4
        on cs4.id_proceso = s.id
       and cs4.rol = p.rol
       and cs4.cuota = 4
       and coalesce(cs4.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs5
        on cs5.id_proceso = s.id
       and cs5.rol = p.rol
       and cs5.cuota = 5
       and coalesce(cs5.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs6
        on cs6.id_proceso = s.id
       and cs6.rol = p.rol
       and cs6.cuota = 6
       and coalesce(cs6.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs7
        on cs7.id_proceso = s.id
       and cs7.rol = p.rol
       and cs7.cuota = 7
       and coalesce(cs7.es_futuro, 0) = 0
  left join av30_simulacion.cuota_semestral cs8
        on cs8.id_proceso = s.id
       and cs8.rol = p.rol
       and cs8.cuota = 8
       and coalesce(cs8.es_futuro, 0) = 0
  left join av30_catastro.catastro_cuota cc
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1
  left join av30_catastro.cuota c01
        on c01.id_catastro_cuota = cc.id
       -- and c01.rol = coalesce(rcc.rol_actual, p.rol)
       and c01.rol = p.rol
       and c01.num_cuota = 1
       and coalesce(cs1.es_futuro, 0) = 0
  left join av30_simulacion.predio_factor frc
        on frc.id_proceso = s.id_avaluo
       and frc.rol = p.rol
       and frc.cod_factor = 'RECAM'
  left join av30_general.cambio_moneda ipc_vigente -- cambio moneda desde eac base a eac
        on ipc_vigente.moneda1 = eab.moneda
       and ipc_vigente.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_av_ex_vigente
        on ipc_av_ex_vigente.moneda1 = p.moneda_avaluo_exento_dw
       and ipc_av_ex_vigente.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and bc1p.rol_bien_comun is null
   and bc2p.rol_bien_comun is null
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
       coalesce(lc.factor_pisos, ''),
       coalesce(lc.factor_guia_comercial, ''),
       coalesce(lc.factor_corrector_comercial, ''),
       coalesce(lc.factor_comuna, ''),
       coalesce(lc.factor_otros, ''),
       coalesce(l.cod_condicion, ''),
       coalesce(lc.factor_condicion, ''),
       coalesce(frc.factor, ''),
       coalesce(e.factor, ''),
       coalesce(l.avaluo, '') as avaluo_anterior,
       coalesce(a.valor_unitario, '') as valor_unitario,
       coalesce(a.avaluo, '') as avaluo,
       -- datos predio
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo, 0) else 0 end as avaluo_predio_anterior,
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
  left join av30_general.exencion e
        on e.codigo = l.cod_exencion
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

SQL_EXPORT_SAS_PREDIOS_VIGENTES_SIMULACION = r'''
select 'id_proceso',
       'simulacion',
       'simulado',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'tipo_sne',
       'comuna',
       'direccion_regional',
       'sector',
       'cod_ah',
       'manzana',
       'destino',
       'cod_ubicacion',
       'superficie',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'vigencia_futura',
       'piso_maximo',
       'factor_exencion',
       'cod_exencion',
       'tipo_avaluo',    -- 'C' (construccion), 'E' (exento), 'G' (global), 'T' (terreno)
       'avaluo',         -- construccion, exento, global, terreno
       'avaluo_construccion_patronal',
       'avaluo_construccion_no_patronal',
       'factor_avaluo_global',
       'ipc_hasta_eac'
 union all
-- vigente, construccion
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pe.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       0 as vigencia_futura,
       coalesce(p.piso_maximo, ''),
       '' as factor_exencion,
       '' as cod_exencion,
       'C' as tipo_avaluo,
       p.avaluo_construccion as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_general.caso_excepcional cex 
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and p.ano_vigencia_desde <= eac.ano 
   and p.avaluo_construccion > 0
 union all
-- vigente, terreno
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pe.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       0 as vigencia_futura,
       coalesce(p.piso_maximo, ''),
       '' as factor_exencion,
       '' as cod_exencion,
       'T' as tipo_avaluo,
       p.avaluo_terreno as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_general.caso_excepcional cex 
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and p.ano_vigencia_desde <= eac.ano 
   and p.avaluo_terreno > 0
 union all
-- vigente, global
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pe.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       0 as vigencia_futura,
       coalesce(p.piso_maximo, ''),
       '' as factor_exencion,
       '' as cod_exencion,
       'G' as tipo_avaluo,
       p.avaluo_global as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       coalesce(fag.factor_avaluo_global, 1.000000) as factor_avaluo_global,
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  left join av30_proceso.factor_avaluo_global fag
        on fag.id_param = s.id_param_factor_avaluo_global
       and fag.eac_base = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_general.caso_excepcional cex 
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and p.ano_vigencia_desde <= eac.ano 
   and p.avaluo_global > 0
 union all
-- vigente, exento
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pe.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       0 as vigencia_futura,
       coalesce(p.piso_maximo, ''),
       -- coalesce(p.factor_exencion, ''),
       -- coalesce(p.cod_exencion, ''),
       '' as factor_exencion,
       '' as cod_exencion,
       'E' as tipo_avaluo,
       p.avaluo_exento as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_general.caso_excepcional cex 
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and p.ano_vigencia_desde <= eac.ano 
   and p.avaluo_exento > 0
 union all
-- simulado, construccion
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pse.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),
       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),
       'C' as tipo_avaluo,
       a.avaluo_construccion as avaluo,
       coalesce(al.avaluo_construccion_patronal, ''),
       coalesce(al.avaluo_construccion_no_patronal, ''),
       0 as factor_avaluo_global,
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio_terreno pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and a.avaluo_construccion > 0
 union all
-- simulado, terreno
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pse.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),
       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),
       'T' as tipo_avaluo,
       a.avaluo_terreno as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio_terreno pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and a.avaluo_terreno > 0
 union all
-- simulado, global
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pse.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),
       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),
       'G' as tipo_avaluo,
       a.avaluo_global as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       coalesce(a.factor_avaluo_global, 1.000000),
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio_terreno pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and a.avaluo_global > 0
 union all
-- simulado, exento
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pse.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),
       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),
       'E' as tipo_avaluo,
       e.avaluo_exento as avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       0 as factor_avaluo_global,
       coalesce(ipc.factor_actualizacion, 1.000000) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = ps.id_proceso
       and al.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio_terreno pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and e.avaluo_exento > 0 -- TODO: revisar, si se quieren los exentos entonces avaluo_exento = avaluo!
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n';
'''

SQL_EXPORT_SAS_LINEAS_VIGENTES_SIMULACION = r'''
select 'id_proceso',
       'simulacion',
       'simulado',
       'rol',
       'tipo_avaluo',    -- 'C' (construccion), 'T' (terreno)
       'num_linea',
       'rol_cnp',
       'eac_base',
       'tipo',
       'tipo_sne',
       'comuna',
       'direccion_regional',
       'sector',
       'cod_ah',
       'manzana',
       'destino',
       'cod_ubicacion',
       'superficie',
       'clase_suelo',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
       'vigencia_futura',
       'piso_maximo',
       'factor_exencion',
       'cod_exencion',
       'avaluo',         -- construccion, terreno
       'avaluo_construccion_patronal',
       'avaluo_construccion_no_patronal',
       'ipc_hasta_eac'
 union all
-- vigente, construccion
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       'C' as tipo_avaluo,
       l.num_linea,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pe.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       '' clase_suelo,
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       0 as vigencia_futura,
       coalesce(p.piso_maximo, ''),
       '' as factor_exencion,
       '' as cod_exencion,
       l.avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_general.caso_excepcional cex 
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and p.ano_vigencia_desde <= eac.ano 
   and p.avaluo_construccion > 0
 union all
-- vigente, terreno
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       'T' as tipo_avaluo,
       l.num_linea,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pe.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       l.cod_clase,
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       0 as vigencia_futura,
       coalesce(p.piso_maximo, ''),
       '' as factor_exencion,
       '' as cod_exencion,
       l.avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_general.caso_excepcional cex 
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac vigente a eac simulacion
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and p.ano_vigencia_desde <= eac.ano 
   and p.avaluo_terreno > 0
 union all
-- simulado, construccion
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       'C' as tipo_avaluo,
       l.num_linea,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pse.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       '' clase_suelo,
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),
       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),
       a.avaluo,
       case when coalesce(l.cod_destino, '-') = 'P' then a.avaluo else 0 end,
       case when coalesce(l.cod_destino, '-') <> 'P' then a.avaluo else 0 end,
       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_construccion = 1
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio_terreno pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and a.avaluo > 0
 union all
-- simulado, terreno
select s.id as id_simulacion,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       'T' as tipo_avaluo,
       l.num_linea,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       cmn.nombre as comuna,
       dre.nombre as direccion_regional,
       pe.sector,
       -- coalesce(pse.cod_ah, '') cod_ah,
       '' as cod_ah,
       coalesce(p.manzana, ''),
       coalesce(d.nombre, '') destino,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       l.cod_clase,
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde <= eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),
       coalesce(ef.factor_exencion, ''),
       coalesce(ef.cod_exencion, ''),
       a.avaluo,
       0 as avaluo_construccion_patronal,
       0 as avaluo_construccion_no_patronal,
       coalesce(ipc.factor_actualizacion, 1) as ipc_hasta_eac
  from av30_proceso.proceso s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       -- and p.cod_comuna = '15108'
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
       and l.tipo_terreno = 1
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_simulacion.linea_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join av30_simulacion.predio_exencion_factor ef
        on ef.id_proceso = ps.id_proceso
       and ef.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio_terreno pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = '0' -- pe.cod_excepcion
  left join av30_general.cambio_moneda ipc -- cambio moneda desde eac base a eac
        on ipc.moneda1 = eab.moneda
       and ipc.moneda2 = eac.moneda
 where s.eac = {eac}
   and s.simulacion in {simulaciones}
   and a.avaluo > 0
  into outfile '{directorio}/{archivo}' 
fields terminated by ';' 
 lines terminated by '\n';
'''
