select 'id_simulacion_avaluo',
       'id_simulacion_contrib',
       'simulacion_avaluo',
       'simulacion_contrib',
       'simulado',
       'rol',
       'rol_cnp',
       'eac_base',
       'tipo',
       'cod_comuna',
       'comuna',
       'cod_direccion_regional',
       'direccion_regional',
       'cod_ah',
       'manzana',
       'num_predio',
       'cod_destino',
       'destino',
       'ano_vigencia_desde',
       'ano_vigencia_hasta',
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
       'avaluo_terreno_simulado',
       'avaluo_construccion_simulado',
       'avaluo_total_simulado',
       'avaluo_exento_simulado',
       'avaluo_terreno',
       'avaluo_construccion',
       'avaluo_total',
       'avaluo_exento',
       'hay_sobretasa',
       'cuota_comparacion',
       'cuota_base',
       'cuota_sin_benef_alza_gradual',
       'cont_adicional',
       'cont_sobretasa',
       'cont_concepto_anterior',
       'cont_cuota1_concepto',
       'cont_cuota2_concepto',
       'cont_neta_1',
       'cont_neta_2',
       'cont_neta_8',
       'hay_bam',
       'cuota1',
       'cuota2',
       'cuota8',
       'cont_neta_anterior',
       'cont_neta_1_simulado',
       'cont_neta_2_simulado',
       'cuota_anterior',
       'cuota1_simulado',
       'cuota2_simulado',
       'f_vig_rea',
       'f_rea_con'

 union all

select sav.id as id_simulacion_avaluo,
       sco.id as id_simulacion_contrib,
       sav.simulacion as simulacion_avaluo,
       sco.simulacion as simulacion_contrib,
       0 as simulado,
       cnt.rol_actual as rol,
       cnt.rol as rol_cnp,
       prc.eac_base,
       prc.tipo,
       prc.cod_comuna,
       cmn.nombre_comuna as comuna,
       cmn.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       coalesce(prc.cod_ah, '') as cod_ah,
       prc.manzana,
       prc.num_predio,
       coalesce(prc.cod_destino, '') as cod_destino,
       coalesce(des.descripcion, '') as destino,
       coalesce(prc.ano_vigencia_desde, '') as ano_vigencia_desde,
       coalesce(prc.ano_vigencia_hasta, '') as ano_vigencia_hasta,
       coalesce(prc.factor_exencion, ''),
       coalesce(prc.cod_exencion, ''),
       0 as tasa_menor_anterior,
       0 as tasa_mayor_anterior,
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.tasa_menor)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.tasa_mayor)), ''),
       0 as avaluo_terreno_anterior,
       0 as avaluo_construccion_anterior,
       0 as avaluo_total_anterior,
       0 as avaluo_exento_anterior,
       0 as avaluo_terreno_simulado,
       0 as avaluo_construccion_simulado,
       0 as avaluo_total_simulado,
       0 as avaluo_exento_simulado,
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_terreno)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_construccion)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_total)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_exento)), ''),
       coalesce(cct.tiene_sobretasa, ''),
       coalesce(cct.cuota_comparacion, ''),
       coalesce(cct.cuota_base, ''),
       coalesce(cct.cuota_sin_alza_gradual, ''),
       coalesce(cct.cuota_adicional, ''),
       coalesce(cct.cuota_sobretasa, ''),
       '' as concepto_anterior,
       coalesce(cct.cuota1_concepto, ''),
       coalesce(cct.cuota2_concepto, ''),
       coalesce(cct.cuota_neta1, ''),
       coalesce(cct.cuota_neta2, ''),
       coalesce(cct.cuota_neta2, ''), -- cuota 8
       coalesce(cct.bam_aplica, ''),
       coalesce(cct.cuota1, ''),
       coalesce(cct.cuota2, ''),
       coalesce(cct.cuota2, ''), -- cuota 8
       '' as cuota_neta2_anterior,
       coalesce(cct.cuota_neta1, ''),
       coalesce(cct.cuota_neta2, ''),
       '' as cuota_anterior,
       coalesce(cct.cuota1, ''),
       coalesce(cct.cuota2, ''),
       coalesce(cab.factor_actualizacion, 1) as f_vig_rea,
       coalesce(cam.factor_actualizacion, 1) as f_rea_con

  from avaluo20.proceso_export exp
  join avaluo20.proceso sco -- proceso contribuciones
        on sco.id = exp.id_proceso
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.contribucion cct -- contribuciones catastro (vigente)
        on cct.id_proceso = sco.id_catastro
       and cct.rol = pre.rol
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = prc.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.destino des 
        on des.cod_destino = prc.cod_destino
  left join avaluo20.eac eab
        on eab.eac = pre.eac_base
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sco.moneda

 union all

select sav.id as id_simulacion_avaluo,
       sco.id as id_simulacion_contrib,
       sav.simulacion as simulacion_avaluo,
       sco.simulacion as simulacion_contrib,
       1 as simulado,
       cnt.rol_actual as rol,
       cnt.rol as rol_cnp,
       pre.eac_base,
       pre.tipo,
       pre.cod_comuna,
       cmn.nombre_comuna as comuna,
       cmn.cod_direccion_regional,
       dr.nombre_direccion_regional as direccion_regional,
       coalesce(pre.cod_ah, '') as cod_ah,
       pre.manzana,
       pre.num_predio,
       coalesce(pre.cod_destino, '') as cod_destino,
       coalesce(des.descripcion, '') as destino,
       coalesce(pre.ano_vigencia_desde, '') as ano_vigencia_desde,
       coalesce(pre.ano_vigencia_hasta, '') as ano_vigencia_hasta,
       coalesce(pre.factor_exencion, ''),
       coalesce(pre.cod_exencion, ''),
       -- coalesce(pre.tasa_menor_anterior, ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.tasa_menor)), ''),
       -- coalesce(pre.tasa_mayor_anterior, ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.tasa_mayor)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.tasa_menor), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.tasa_mayor), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_terreno)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_construccion)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_total)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * round(coalesce(cab.factor_actualizacion, 1) * prc.avaluo_exento)), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_terreno), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_construccion), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_total), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_exento), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_terreno), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_construccion), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_total), ''),
       coalesce(round(coalesce(cam.factor_actualizacion, 1) * pre.avaluo_exento), ''),
       coalesce(cnt.tiene_sobretasa, ''),
       coalesce(cnt.cuota_comparacion, ''),
       coalesce(cnt.cuota_base, ''),
       coalesce(cnt.cuota_sin_alza_gradual, ''),
       coalesce(cnt.cuota_adicional, ''),
       coalesce(cnt.cuota_sobretasa, ''),
       coalesce(cct.cuota2_concepto, cct.cuota1_concepto, ''), -- concepto anterior
       coalesce(cnt.cuota1_concepto, ''),
       coalesce(cnt.cuota2_concepto, ''),
       coalesce(cnt.cuota_neta1, ''),
       coalesce(cnt.cuota_neta2, ''),
       coalesce(cnt.cuota_neta2, ''), -- cuota 8
       coalesce(cnt.bam_aplica, ''),
       coalesce(cnt.cuota1, ''),
       coalesce(cnt.cuota2, ''),
       coalesce(cnt.cuota2, ''), -- cuota 8
       coalesce(cct.cuota_neta2, cct.cuota_neta1, ''),
       coalesce(cnt.cuota_neta1, ''),
       coalesce(cnt.cuota_neta2, ''),
       coalesce(cct.cuota2, cct.cuota1, ''),
       coalesce(cnt.cuota1, ''),
       coalesce(cnt.cuota2, ''),
       coalesce(cab.factor_actualizacion, 1) as f_vig_rea,
       coalesce(cam.factor_actualizacion, 1) as f_rea_con

  from avaluo20.proceso_export exp
  join avaluo20.proceso sco -- proceso contribuciones
        on sco.id = exp.id_proceso
  join avaluo20.proceso sav -- proceso avaluo
        on sav.id = coalesce(sco.id_proceso_avaluo, sco.id)
  join avaluo20.eac 
        on eac.eac = sav.eac
  join avaluo20.predio pre
        on pre.id_proceso = sav.id
       and pre.ano_vigencia_desde < eac.ano
  join avaluo20.predio prc -- predio anterior (catastro)
        on prc.id_proceso = sco.id_catastro
       and prc.rol = pre.rol
  join avaluo20.contribucion cnt -- contribuciones simulacion
        on cnt.id_proceso = sco.id
       and cnt.rol = pre.rol
  left join avaluo20.contribucion cct -- contribuciones catastro (vigente)
        on cct.id_proceso = sco.id_catastro
       and cct.rol = pre.rol
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.destino des 
        on des.cod_destino = pre.cod_destino
  left join avaluo20.eac eab
        on eab.eac = pre.eac_base
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sco.moneda

  into outfile 'export/contribuciones.csv' 
fields optionally enclosed by '"' 
       terminated by ';' 
 lines terminated by '\n';
