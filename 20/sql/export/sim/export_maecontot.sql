use avaluo20;

select 'comuna_actual',
       'manzana_actual',
       'predio_actual',
       'pre_avl_total',
       'pre_avl_exento',
       'pre_avl_afecto',
       'pre_avl_exento_ajustado',
       'reav_avl_total',
       'reav_avl_exento',
       'reav_avl_afecto',
       'pre_neta',
       'pre_adicional',
       'pre_sobretasa',
       'pre_st_0275',
       'cuota_comparacion',
       'cuota_base',
       'ind_cuota_base',
       'pre_total_pago', -- cuota anterior, ajustada
       'pre_concepto',
       'reav1_neta',
       'reav1_adicional',
       'reav1_sobretasa',
       'reav1_sin_alza_gradual',
       'reav1_total',
       'reav1_concepto',
       'reav2_neta',
       'reav2_adicional',
       'reav2_sobretasa',
       'reav2_sin_alza_gradual',
       'reav2_total',
       'reav2_concepto',
       'destino',
       'ubicacion',
       'ano_termino_exencion',
       'simulacion',
       'es_sne',
       'afecto_coef_comercial',
       'es_dfl2',
       'vigencia_futura',
       'area_homogenea',
       'tiene_bien_comun',
       'es_padre',
       'tipo_carta',
       'eac_origen',
       'area_homogenea_origen',
       'contribucion_con_bam',
       'cod_exencion1',
       'fin_exencion1',
       'cod_exencion2',
       'fin_exencion2',
       'rut_propietario',
       'rut_propietario_dv',
       'comuna_cnp',
       'manzana_cnp',
       'predio_cnp'

 union all

select *
  from (
select pre.cod_comuna,
       pre.manzana,
       pre.num_predio,       
       -- round(round(coalesce(prc.avaluo_total, 0) * coalesce(cab.factor_actualizacion, 1))
       --     * coalesce(cam.factor_actualizacion, 1)) av_total_ant,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_total_anterior, 0) end as avaluo_total_anterior,
       -- round(round(coalesce(prc.avaluo_exento, 0) * coalesce(cab.factor_actualizacion, 1))
       --     * coalesce(cam.factor_actualizacion, 1)) av_exento_ant,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_exento_anterior, 0) end as avaluo_exento_anterior,
       -- round(round(coalesce(prc.avaluo_total, 0) * coalesce(cab.factor_actualizacion, 1))
       --     * coalesce(cam.factor_actualizacion, 1)) 
       -- - round(round(coalesce(prc.avaluo_exento, 0) * coalesce(cab.factor_actualizacion, 1)) 
       --     * coalesce(cam.factor_actualizacion, 1)) av_afecto_ant,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_total_anterior, 0) - coalesce(cnt.avaluo_exento_anterior, 0) end as avaluo_afecto_anterior,
       -- round(round(coalesce(prc.avaluo_exento, 0) * coalesce(cab.factor_actualizacion, 1))
       --     * coalesce(cam.factor_actualizacion, 1)) av_exento_ant_ajust,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_exento_anterior, 0) end as avaluo_exento_anterior_ajust,
       -- round(coalesce(pre.avaluo_total, 0) * coalesce(cam.factor_actualizacion, 1)) av_total,
       coalesce(cnt.avaluo_total, 0) as avaluo_total,
       -- round(coalesce(pre.avaluo_exento, 0) * coalesce(cam.factor_actualizacion, 1)) av_exento,
       coalesce(cnt.avaluo_exento, 0) as avaluo_exento,
       -- round(coalesce(pre.avaluo_total, 0) * coalesce(cam.factor_actualizacion, 1)) 
       -- - round(coalesce(pre.avaluo_exento, 0) * coalesce(cam.factor_actualizacion, 1)) av_afecto,
       coalesce(cnt.avaluo_total, 0) - coalesce(cnt.avaluo_exento, 0) as avaluo_afecto,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota_neta2, 0) end as cuota_neta_ant,

       -- 19/12/2022: se elimina factor de actualizacion a requerimiento de Gabriel,
       --             revisar para entender
       -- round(coalesce(cct.cuota_adicional, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_adicional_ant,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota_adicional, 0) end as cuota_adicional_ant,
       -- round(coalesce(cct.cuota_sobretasa, 0) * coalesce(cam.factor_actualizacion, 1)) sobretasa_ant,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota_sobretasa, 0) end as sobretasa_ant,

       0 as sobretasa0275_ant,
       -- round(coalesce(cnt.cuota_comparacion, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_comparacion,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.cuota_comparacion, 0) end as cuota_comparacion,
       -- round(coalesce(cnt.cuota_base, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_base,
       coalesce(cnt.cuota_base, 0) as cuota_base,
       case when cnt.bam_aplica = 1 then 4 else 1 end ind_cuota_base, -- falta caso 2 (ficticia)
       -- round(round(coalesce(cct.cuota2, 0) * coalesce(cab.factor_actualizacion, 1))
       --     * coalesce(cam.factor_actualizacion, 1)) cuota_ant,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota2, 0) end as cuota_anterior,
       case when cnt.es_futuro = 1 then '0' else coalesce(cct.cuota2_concepto, '0') end as concepto_ant,
       -- round(coalesce(cnt.cuota_neta1, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_neta1,
       coalesce(cnt.cuota_neta1, 0) as cuota_neta1,
       -- round(coalesce(cnt.cuota_adicional, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_adicional1,
       coalesce(cnt.cuota_adicional, 0) as cuota_adicional1,
       -- round(coalesce(cnt.cuota_sobretasa, 0) * coalesce(cam.factor_actualizacion, 1)) sobretasa1,
       coalesce(cnt.cuota_sobretasa, 0) as sobretasa1,
       -- round(coalesce(cnt.cuota_sin_alza_gradual, 0) * coalesce(cam.factor_actualizacion, 1)) sin_alza_gradual1,
       coalesce(cnt.cuota_sin_alza_gradual, 0) as sin_alza_gradual1,
       -- round(coalesce(cnt.cuota1, 0) * coalesce(cam.factor_actualizacion, 1)) cuota1,
       coalesce(cnt.cuota1, 0) as cuota1,
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc, '0') concepto1,
       -- round(coalesce(cnt.cuota_neta2, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_neta2,
       coalesce(cnt.cuota_neta2, 0) as cuota_neta2,
       -- round(coalesce(cnt.cuota_adicional, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_adicional2,
       -- TODO: agregar columna calc cuota_adicional2
       coalesce(cnt.cuota_adicional_ext, cnt.cuota_adicional_calc_par, 0) as cuota_adicional2, 
       -- round(coalesce(cnt.cuota_sobretasa, 0) * coalesce(cam.factor_actualizacion, 1)) sobretasa2,
       -- TODO: agregar columna calc cuota_sobretasa2
       coalesce(cnt.cuota_sobretasa_ext, cnt.cuota_sobretasa_calc_par, 0) as sobretasa2,
       -- round(coalesce(cnt.cuota_sin_alza_gradual, 0) * coalesce(cam.factor_actualizacion, 1)) sin_alza_gradual2,
       coalesce(cnt.cuota_sin_alza_gradual, 0) as sin_alza_gradual2,
       -- round(coalesce(cnt.cuota2, 0) * coalesce(cam.factor_actualizacion, 1)) cuota2,
       coalesce(cnt.cuota2, 0) as cuota2,
       coalesce(cnt.cuota2_concepto, cnt.cuota2_concepto_calc, '0') concepto2,
       coalesce(pre.cod_destino, ' ') destino,
       coalesce(pre.cod_ubicacion, ' ') ubicacion,
       coalesce(pre.ano_exencion, 0) ano_exencion,
       lpad(cast(cast(sco.simulacion as unsigned) as char), 2, '0') simulacion,
       case when pre.es_sne = 1 then 'S' else 'N' end es_sne,
       case when min(lcc.num_linea) is null then 'N' else 'S' end afecto_coef_comercial,
       case when e1.cod_exencion is null and e2.cod_exencion is null then 'N' else 'S' end es_dfl2,
       case when pre.ano_vigencia_desde >= eac.ano then 'S' else 'N' end as vigencia_futura,
       coalesce(pre.cod_ah, ' ') area_homogenea,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when pre.tipo = 'RP' then 'S' else 'N' end es_padre,
       ' ' as tipo_carta,
       pre.eac_base eac_origen,
       coalesce(pre.cod_ah_anterior, ' ') area_homogenea_ant,
       -- round(coalesce(cnt.cuota1, 0) * coalesce(cam.factor_actualizacion, 1)) contrib_con_bam,
       coalesce(cnt.cuota1, 0) as contrib_con_bam,
       lpad(coalesce(pre.cod_exencion1, ''), 3, '0') exencion1,
       coalesce(pre.ano_exencion1, 0) fin_exencion1,
       lpad(coalesce(pre.cod_exencion2, ''), 3, '0') exencion2,
       coalesce(pre.ano_exencion2, 0) fin_exencion2,
       lpad(coalesce(prc.rut_propietario_num, ''), 8, ' ') rut_propietario,
       lpad(coalesce(prc.rut_propietario_dv, ''), 1, ' ') dv_propietario,
       pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp
       
  from avaluo20.v_ultima_simulacion sco
  -- from avaluo20.proceso sco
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
  /*
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = sco.moneda
  */
  left join avaluo20.linea lcc
        on lcc.id_proceso = pre.id_proceso
       and lcc.rol = pre.rol
       and lcc.tipo_construccion = 1
       and (coalesce(lcc.factor_guia_comercial, 1) <> 1 or coalesce(lcc.factor_corrector_comercial, 1) <> 1)

  left join exencion e1
        on e1.cod_exencion = pre.cod_exencion1
       and e1.exencion_dfl2 = 1
       and pre.ano_exencion1 >= eac.ano 
  left join exencion e2
        on e2.cod_exencion = pre.cod_exencion2
       and e2.exencion_dfl2 = 1
       and pre.ano_exencion2 >= eac.ano 

 -- where sco.id = 334

 group by 
       pre.cod_comuna,
       pre.manzana,
       pre.num_predio,       
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_total_anterior, 0) end,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_exento_anterior, 0) end,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_total_anterior, 0) - coalesce(cnt.avaluo_exento_anterior, 0) end,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.avaluo_exento_anterior, 0) end,
       coalesce(cnt.avaluo_total, 0),
       coalesce(cnt.avaluo_exento, 0),
       coalesce(cnt.avaluo_total, 0) - coalesce(cnt.avaluo_exento, 0),
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota_neta2, 0) end,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota_adicional, 0) end,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota_sobretasa, 0) end,
       case when cnt.es_futuro = 1 then 0 else coalesce(cnt.cuota_comparacion, 0) end,
       coalesce(cnt.cuota_base, 0),
       case when cnt.bam_aplica = 1 then 4 else 1 end,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota2, 0) end,
       case when cnt.es_futuro = 1 then '0' else coalesce(cct.cuota2_concepto, '0') end,
       coalesce(cnt.cuota_neta1, 0),
       coalesce(cnt.cuota_adicional, 0),
       coalesce(cnt.cuota_sobretasa, 0),
       coalesce(cnt.cuota_sin_alza_gradual, 0),
       coalesce(cnt.cuota1, 0),
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc, '0'),
       coalesce(cnt.cuota_neta2, 0),
       coalesce(cnt.cuota_adicional, 0),
       coalesce(cnt.cuota_sobretasa, 0),
       coalesce(cnt.cuota_adicional_ext, cnt.cuota_adicional_calc_par, 0),
       coalesce(cnt.cuota_sobretasa_ext, cnt.cuota_sobretasa_calc_par, 0),
       coalesce(cnt.cuota_sin_alza_gradual, 0),
       coalesce(cnt.cuota2, 0),
       coalesce(cnt.cuota2_concepto, cnt.cuota2_concepto_calc, '0'),
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.cod_ubicacion, ' '),
       coalesce(pre.ano_exencion, 0),
       lpad(cast(cast(sco.simulacion as unsigned) as char), 2, '0'),
       case when pre.es_sne = 1 then 'S' else 'N' end,
       case when e1.cod_exencion is null and e2.cod_exencion is null then 'N' else 'S' end,
       case when pre.ano_vigencia_desde >= eac.ano then 'S' else 'N' end,
       coalesce(pre.cod_ah, ' '),
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       pre.eac_base,
       coalesce(pre.cod_ah_anterior, ' '),
       coalesce(cnt.cuota1, 0),
       lpad(coalesce(pre.cod_exencion1, ''), 3, '0'),
       coalesce(pre.ano_exencion1, 0),
       lpad(coalesce(pre.cod_exencion2, ''), 3, '0'),
       coalesce(pre.ano_exencion2, 0),
       lpad(coalesce(prc.rut_propietario_num, ''), 8, ' '),
       lpad(coalesce(prc.rut_propietario_dv, ''), 1, ' '),
       pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp
 order by
       pre.cod_comuna,
       pre.manzana,
       pre.num_predio
       ) t

  into outfile 'export/brmaecontot.csv' 

  -- into outfile 'export/brmaecontot_sim0_dep2022.csv' 
  -- into outfile 'export/brmaecontot_sim1_dep2023.csv' 
  -- into outfile 'export/brmaecontot_sim2_dep2023_sin_ff.csv'
  -- into outfile 'export/brmaecontot_sim3_dep2023_ajter_07.csv' 
fields terminated by '|' 
 lines terminated by '\n';
