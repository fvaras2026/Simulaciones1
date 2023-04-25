select 'id_proceso',
       'simulacion',
       'simulado',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'tipo_sne',
       'rol_padre',
       'num_lineas_terreno',
       'num_lineas_construccion',
       'cod_comuna',
       'comuna',
       'cod_direccion_regional',
       'direccion_regional',
       'orden_direccion_regional',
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
       'factor_exencion',
       'cod_exencion',
       'tasa_menor_anterior',
       'tasa_mayor_anterior',
       'tasa_menor',
       'tasa_mayor',
       'avaluo_terreno_anterior',
       'avaluo_construccion_anterior',
       'avaluo_total_anterior',
       'avaluo_exento_anterior',
       'avaluo_exento_comuna_anterior',
       'avaluo_exento_factor_anterior',
       'avaluo_exento_partes_anterior',
       'avaluo_exento_destino_anterior',
       'ipc_eac_anterior_vigente',
       'avaluo_terreno',
       'avaluo_construccion',
       'avaluo_global',
       'factor_avaluo_global',
       'avaluo_partes',
       'avaluo_bienes_comunes',
       'avaluo_total',
       'avaluo_exento_comuna',
       'avaluo_exento_factor',
       'avaluo_exento_partes',
       'avaluo_exento_destino',
       'avaluo_exento',
       'hay_reavaluo',
       'hay_sobretasa',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_benef_alza_gradual',
       'cuota1',
       'cuota2',
       'rol_bc',
       'factor_prorrateo_bc',
       'avaluo_bc',
       'avaluo_bc_prorrateado',
       'ipc_eacbase_eac',
       'tiene_bien_comun',
       'bc1_rol',
       'bc1_avaluo',
       'bc1_factor_prorrateo',
       'bc2_rol',
       'bc2_avaluo',
       'bc2_factor_prorrateo'

 union all

select s.id,
       cast(s.simulacion as signed) as simulacion,
       0 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       coalesce(p.rol_padre, ''),
       coalesce(pe.num_lineas_terreno, ''),
       coalesce(pe.num_lineas_construccion, ''),
       p.cod_comuna,
       cmn.nombre as comuna,
       cmn.cod_direccion_regional,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
       coalesce(p.anulacion_sobretasa, ''),
       coalesce(p.tipo_abandono, ''),
       coalesce(p.fin_periodo, ''),
       coalesce(pe.cod_ah, '') cod_ah_anterior,
       coalesce(pe.cod_ah, '') cod_ah,
       
       -- factores se toman de pre (y no de prc), para evitar los null
       -- (la informacion solo es usada en filtros, asi que no hay problema)
       coalesce(pe.factor_altura, ''),
       coalesce(pe.cod_excepcion, ''),
       coalesce(concat(pe.cod_excepcion, ' - ', coalesce(cex.nombre, ' ')), '') as excepcion,
       coalesce(pe.factor_excepcion, ''),
       coalesce(pe.factor_frente_fondo, ''),
       coalesce(pe.factor_superficie, ''),
       coalesce(pe.factor_ah, ''),
       coalesce(pe.factor_guia_terreno, ''),
       coalesce(pe.factor_corrector_terreno, ''),
       coalesce(pe.factor_rebaja_camino, ''),
       0 as valor_unitario_terreno,

       coalesce(p.manzana, ''),
       coalesce(p.num_predio, ''),
       coalesce(p.cod_destino, ''),
       coalesce(dep.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion_anterior,
       coalesce(p.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       coalesce(p.factor_exencion, ''),
       coalesce(p.cod_exencion, ''),

       case when tc00.eac is not null then tc00.tasa1
            when td00.eac is not null then td00.tasa1
            else                           t00.tasa1
       end,
       coalesce(case when tc00.eac is not null then tc00.tasa2
                     when td00.eac is not null then td00.tasa2
                     else                           t00.tasa2
                end, ''),
       case when tc0.eac is not null then tc0.tasa1
            when td0.eac is not null then td0.tasa1
            else                          t0.tasa1
       end,
       coalesce(case when tc0.eac is not null then tc0.tasa2
                     when td0.eac is not null then td0.tasa2
                     else                          t0.tasa2
                end, ''),

       0 as avaluo_terreno_anterior,
       0 as avaluo_construccion_anterior,
       0 as avaluo_total_anterior,
       0 as avaluo_exento_anterior,
       0 as avaluo_exento_comuna_anterior,
       0 as avaluo_exento_factor_anterior,
       0 as avaluo_exento_partes_anterior,
       0 as avaluo_exento_habita_anterior,
       coalesce(cam.factor_actualizacion, 1) as ipc_eac_anterior_vigente,

       case when p.ano_vigencia_desde < eac.ano then coalesce(p.avaluo_terreno, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(p.avaluo_construccion, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(p.avaluo_global, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(eac_base.factor_avaluo_global, 0) else 0 end,
       0 as avaluo_partes,
       0 as avaluo_bienes_comunes,
       case when p.ano_vigencia_desde < eac.ano then coalesce(p.avaluo, 0) else 0 end,
       0 as avaluo_exento_comuna,
       0 as avaluo_exento_factor,
       0 as avaluo_exento_partes,
       0 as avaluo_exento_destino,
       case when p.ano_vigencia_desde < eac.ano then coalesce(p.avaluo_exento, 0) else 0 end,
       
       0 as hay_reavaluo,
       0 as hay_sobretasa,
       0 as cuota_comparacion,
       0 as cuota_base,
       0 as cuota_sin_alza_gradual,
       0 as cuota1, -- coalesce(cnt.cuota_anterior, ''),
       0 as cuota2, -- coalesce(cnt.cuota_anterior, ''),
       '' as rol_bc,
       '' as factor_prorrateo_bc,
       0 as avaluo_bc,
       0 as avaluo_bc_prorrateado,
       coalesce(cam.factor_actualizacion, ''),
       coalesce(p.tiene_bien_comun, ''),
       '' as bc1_rol,
       0 as bc1_avaluo,
       0 as bc1_factor_prorrateo,
       '' as bc2_rol,
       0 as bc2_avaluo,
       0 as bc2_factor_prorrateo

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = s.id
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = coalesce(s.id_avaluo, s.id)
       -- and p.ano_vigencia_desde < eac.ano
       and a.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino dep
        on dep.codigo = p.cod_destino
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  
  -- join con p.cod_excepcion, para evitar los null de p.cod_excepcion
  -- (la informacion solo es usada en filtros, asi que no hay problema)
  left join av30_general.caso_excepcional cex 
        on cex.codigo = pe.cod_excepcion

  left join av30_proceso.tasas tc00
        on tc00.eac = p.eac_base
       and tc00.cod_comuna = p.cod_comuna
       and tc00.cod_destino is null
  left join av30_proceso.tasas td00
        on td00.eac = p.eac_base
       and td00.cod_comuna is null
       and td00.cod_destino = p.cod_destino
  left join av30_proceso.tasas t00
        on t00.eac = p.eac_base
       and t00.cod_comuna is null
       and t00.cod_destino is null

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

  left join av30_simulacion.cuota_semestral cnt
        on cnt.id_proceso = s.id 
       and cnt.rol = p.rol 
  left join av30_general.cambio_moneda cam -- cambio moneda desde eac base a eac
        on cam.moneda1 = eab.moneda
       and cam.moneda2 = eac.moneda

 union all

select s.id,
       cast(s.simulacion as signed) as simulacion,
       1 as simulado,
       p.rol_actual,
       p.rol as rol_cnp,
       p.eac_base,
       p.tipo,
       coalesce(p.tipo_sne, ''),
       coalesce(p.rol_padre, ''),
       coalesce(pe.num_lineas_terreno, ''),
       coalesce(pe.num_lineas_construccion, ''),
       p.cod_comuna,
       cmn.nombre as comuna,
       cmn.cod_direccion_regional,
       dre.nombre as direccion_regional,
       dre.orden as orden_direccion_regional,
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
       coalesce(pse.factor_rebaja_camino, ''),
       coalesce(pse.valor_unitario_terreno, ''),

       coalesce(p.manzana, ''),
       coalesce(p.num_predio, ''),
       coalesce(p.cod_destino, ''),
       coalesce(d.nombre, '') destino,
       coalesce(p.cod_ubicacion, '') ubicacion_anterior,
       coalesce(ps.cod_ubicacion, '') ubicacion,
       coalesce(p.superficie, ''),
       coalesce(p.ano_vigencia_desde, ''),
       coalesce(p.ano_vigencia_hasta, ''),
       case when p.ano_vigencia_desde < eac.ano then 0 else 1 end vigencia_futura,
       coalesce(p.piso_maximo, ''),

       coalesce(p.factor_exencion, ''),
       coalesce(p.cod_exencion, ''),

       case when tc0.eac is not null then tc0.tasa1
            when td0.eac is not null then td0.tasa1
            else                          t0.tasa1
       end,
       coalesce(case when tc0.eac is not null then tc0.tasa2
                     when td0.eac is not null then td0.tasa2
                     else                          t0.tasa2
                end, ''),
       case when tc.id_proceso is not null then tc.tasa1
            when td.id_proceso is not null then td.tasa1
            else                                t.tasa1
       end,
       coalesce(case when tc.id_proceso is not null then tc.tasa2
                     when td.id_proceso is not null then td.tasa2
                     else                                t.tasa2
                end, ''),

       case when p.ano_vigencia_desde < eac.ano then coalesce(a.avaluo_terreno, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(a.avaluo_construccion, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(a.avaluo, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(e.avaluo_exento, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(e.avaluo_exento_comuna, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(e.avaluo_exento_factor, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(e.avaluo_exento_partes, 0) else 0 end,
       case when p.ano_vigencia_desde < eac.ano then coalesce(e.avaluo_exento_destino, 0) else 0 end,

       coalesce(cam.factor_actualizacion, 1) as ipc_eac_anterior_vigente,

       coalesce(a.avaluo_terreno, ''),
       coalesce(a.avaluo_construccion, ''),
       coalesce(a.avaluo_global, ''),
       coalesce(a.factor_avaluo_global, ''),
       coalesce(pre.avaluo_partes, ''),
       coalesce(pre.avaluo_bienes_comunes, ''),
       coalesce(pre.avaluo_total, ''),
       coalesce(pre.avaluo_exento_comuna, ''),
       coalesce(pre.avaluo_exento_factor, ''),
       coalesce(pre.avaluo_exento_partes, ''),
       coalesce(pre.avaluo_exento_habitacional, ''),
       coalesce(pre.avaluo_exento, ''),

       coalesce(pre.hay_reavaluo, ''),
       coalesce(pre.hay_sobretasa, ''),
       coalesce(cnt.cuota_comparacion, ''),
       coalesce(pre.cuota_base, ''),
       coalesce(cnt.cuota_sin_alza_gradual, ''),
       coalesce(cnt.cuota1, ''),
       coalesce(cnt.cuota2, ''),
       coalesce(pre.rol_bc_1, ''),
       coalesce(pre.factor_prorrateo_bc_1, ''),
       coalesce(pre.avaluo_bc_1, ''),
       coalesce(pre.avaluo_bc_prorrateado_1, ''),
       coalesce(cms.factor_actualizacion, ''),
       coalesce(pre.tiene_bien_comun, ''),
       coalesce(b1.rol, ''),
       coalesce(b1.avaluo_total, 0),
       case when b1.rol is null then 0 else bc1.factor_prorrateo end,
       coalesce(b2.rol, ''),
       coalesce(b2.avaluo_total, 0),
       case when b2.rol is null then 0 else bc2.factor_prorrateo end

  from avaluo30.v_proceso_export s
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
  join av30_simulacion.predio ps
        on ps.id_proceso = coalesce(s.id_avaluo, s.id)
       and ps.rol = p.rol
  join av30_proceso.eac eab -- eac base (origen)
        on eab.eac = p.eac_base
  join av30_proceso.eac_base
        on eac_base.id_proceso = ps.id_proceso
       and eac_base.eac_base = p.eac_base
       and eac_base.procesar = 1

  join av30_simulacion.predio_avaluo a
        on a.id_proceso = ps.id_proceso
       and a.rol = p.rol
  join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = ps.id_proceso
       and e.rol = p.rol
  left join av30_general.comuna cmn
        on cmn.codigo = p.cod_comuna
  left join av30_general.direccion_regional dre
        on dre.codigo = cmn.cod_direccion_regional
  left join av30_general.destino d
        on d.codigo = p.cod_destino
  left join av30_general.caso_excepcional cex
        on cex.codigo = p.cod_excepcion
  -- left join avaluo20.contribucion cnt
  --       on cnt.id_proceso = s.id
  --      and cnt.rol = pre.rol
  left join av30_catastro_ext.predio pe -- predio catastro, data adicional
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_simulacion_ext.predio pse -- predio simulacion, data adicional
        on pse.id_proceso = ps.id_proceso
       and pse.rol = p.rol

  left join av30_catastro.bien_comun bc1
        on bc1.id_proceso = ps.id_proceso
       and bc1.rol_predio = p.rol
  left join av30_catastro.predio b1
        on b1.id_proceso = ps.id_proceso
       and b1.rol = bc1.rol_bien_comun
       and b1.tipo = 'BC'
  left join av30_catastro.bien_comun bc1p
        on bc1p.id_proceso = ps.id_proceso
       and bc1p.rol_predio = p.rol
       and bc1p.rol_bien_comun < bc1.rol_bien_comun

  left join av30_catastro.bien_comun bc2
        on bc2.id_proceso = ps.id_proceso
       and bc2.rol_predio = p.rol
       and bc2.rol_bien_comun > bc1.rol_bien_comun
  left join av30_catastro.predio b2
        on b2.id_proceso = ps.id_proceso
       and b2.rol = bc2.rol_bien_comun
       and b2.tipo = 'BC'
  left join av30_catastro.bien_comun bc2p
        on bc2p.id_proceso = ps.id_proceso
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

  left join av30_param_giro.tasas tc
        on tc.id_proceso = ps.id_proceso
       and tc.es_final = 1
       and tc.cod_comuna = p.cod_comuna
       and tc.cod_destino is null
  left join av30_param_giro.tasas td
        on td.id_proceso = ps.id_proceso
       and td.es_final = 1
       and td.cod_comuna is null
       and td.cod_destino = p.cod_destino
  left join av30_param_giro.tasas t
        on t.id_proceso = ps.id_proceso
       and t.es_final = 1
       and t.cod_comuna is null
       and t.cod_destino is null

  left join av30_general.cambio_moneda cam -- cambio moneda desde eac base a eac
        on cam.moneda1 = eab.moneda
       and cam.moneda2 = eac.moneda

 where bc1p.rol_bien_comun is null
   and bc2p.rol_bien_comun is null

 -- order by 1, 3, 5)

  into outfile 'export/sas/predios.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
