-- TODO: obtener bienes comunes, 
--       por ahora paso de eso dado que no hay bc en avaluo agricola
-- TODO: obtener AH desde lineas, 
--       por ahora paso de eso dado que no hay AH en avaluo agricola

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
       -- 'avaluo_exento_comuna_anterior',
       -- 'avaluo_exento_factor_anterior',
       -- 'avaluo_exento_partes_anterior',
       -- 'avaluo_exento_destino_anterior',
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
       'avaluo_exento_comuna',
       'avaluo_exento_factor',
       'avaluo_exento_lineas',
       'avaluo_exento_partes',
       'avaluo_exento_destino',
       'avaluo_exento',
       -- 'hay_reavaluo',
       -- 'hay_sobretasa',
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
select -- s.id,
       354 as id_simulacion,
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
       coalesce(pe.cod_ah, '') cod_ah_anterior,
       coalesce(pse.cod_ah, '') cod_ah,
       coalesce(pse.factor_altura, ''),
       coalesce(pse.cod_excepcion, ''),
       coalesce(concat(pse.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(pse.factor_excepcion, ''),
       coalesce(pse.factor_frente_fondo, ''),
       coalesce(pse.factor_superficie, ''),
       coalesce(pse.factor_ah, ''),
       coalesce(pse.factor_guia_terreno, ''),
       coalesce(pse.factor_corrector_terreno, ''),
       -- coalesce(pse.factor_rebaja_camino, ''),
       coalesce(frc.factor, ''), -- factor rebaja camino (aun no cargamos av30_simulacion_ext.predio)
       coalesce(pse.valor_unitario_terreno, ''),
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
       coalesce(p.piso_maximo, ''),
       coalesce(ef.cod_exencion, ''),
       coalesce(ef.ano_exencion, ''),
       coalesce(ef.factor_exencion, ''),
       coalesce(case when tc0.eac is not null then tc0.tasa1
                     when td0.eac is not null then td0.tasa1
                     else                          t0.tasa1
                end, ''),
       coalesce(case when tc0.eac is not null then tc0.tasa2
                     when td0.eac is not null then td0.tasa2
                     else                          t0.tasa2
                end, ''),
       coalesce(t.tasa1, ''),
       coalesce(t.tasa2, ''),
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_terreno, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_construccion, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo, 0) else 0 end,
       case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento_dw, 0) else 0 end,
       case when p.moneda_avaluo_exento_dw = eac.moneda then 1.0 else coalesce(ipc_av_ex_vigente.factor_actualizacion, '') end as ipc_avaluo_exento_anterior,
       -- case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento_comuna, 0) else 0 end,
       -- case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento_factor, 0) else 0 end,
       -- case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento_partes, 0) else 0 end,
       -- case when p.ano_vigencia_desde <= eac.ano then coalesce(p.avaluo_exento_destino, 0) else 0 end,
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
       coalesce(e.avaluo_exento_comuna, ''),
       coalesce(e.avaluo_exento_factor, ''),
       coalesce(e.avaluo_exento_linea, ''),
       coalesce(e.avaluo_exento_partes, ''),
       coalesce(e.avaluo_exento_destino, ''),
       coalesce(e.avaluo_exento, ''),
       -- coalesce(p.hay_reavaluo, ''),
       -- coalesce(p.hay_sobretasa, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.neta else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.sobretasa else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.adicional else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then c01.total else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_comparacion else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_base else 0 end, ''),
       coalesce(case when coalesce(cs1.es_futuro, 0) = 0 then cbs.cuota_sag_semestral else 0 end, ''),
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
  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
      /* and p.rol in('011010343000720',
                    '011010343000725',
                    '072020037300117',
                    '072020037300118',
                    '072020037300119',
                    '072020037300120',
                    '164010450500115'
                   ) */
       -- and p.cod_comuna = '01101'
  -- join avaluo30.conjunto_predios cp
  --       on cp.id_conjunto = 1
  --      and cp.rol = p.rol
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  /*
  join av30_proceso.eac_base
        on eac_base.id_proceso = ps.id_proceso
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  */
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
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
  left join av30_simulacion_ext.predio pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol
  left join av30_general.caso_excepcional cex
        on cex.codigo = pe.cod_excepcion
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
  left join av30_proceso.tasas tc0
        on tc0.eac = s.eac
       and tc0.cod_comuna = p.cod_comuna
       and tc0.cod_destino is null
  left join av30_proceso.tasas td0
        on td0.eac = s.eac
       and td0.cod_comuna is null
       and td0.cod_destino = p.cod_destino
  left join av30_proceso.tasas t0
        on t0.eac = s.eac
       and t0.cod_comuna is null
       and t0.cod_destino is null
  left join av30_param_giro.tasas t
        on t.id_proceso = s.id 
       and t.cod_comuna = p.cod_comuna
       and t.cod_destino = p.cod_destino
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
  -- left join av30_general.rol_cambio_comuna rcc 
  --       on rcc.rol_cnp = p.rol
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
 where bc1p.rol_bien_comun is null
   and bc2p.rol_bien_comun is null
 -- order by 1, 3, 5)
  into outfile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/sas/predios.csv' 
  -- into outfile 'export/sas/predios.csv' 
fields -- optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
