/*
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
*/
select p.cod_comuna,
       p.manzana,
       p.num_predio,
       
       case when cs.es_futuro = 1 then 0 else cb.avaluo_anterior end as avaluo_vig,
       case when cs.es_futuro = 1 then 0 else cb.avaluo_exento_anterior end as avaluo_exento_vig,
       case when cs.es_futuro = 1 then 0 else cb.avaluo_anterior - cb.avaluo_exento_anterior end as avaluo_afecto_vig,
       -- esta columna es el avaluo afecto vigente ajustado, pero todo esta ajustado, asi que no tiene sentido
       -- (es igual a la columna anterior)
       case when cs.es_futuro = 1 then 0 else cb.avaluo_anterior - cb.avaluo_exento_anterior end as avaluo_afecto_vig_ajust,
       case when cs.es_futuro = 1 then 0 else cb.avaluo end as avaluo_sim,
       case when cs.es_futuro = 1 then 0 else cb.avaluo_exento end as avaluo_exento_sim,
       case when cs.es_futuro = 1 then 0 else cb.avaluo - cb.avaluo_exento end as avaluo_afecto_sim,

       -- TODO: revisar, falta IPC, supongo que deberia agregarse!
       case when cs.es_futuro = 1 then 0 else coalesce(c.neta, 0) end as cuota_neta_vig,
       case when cs.es_futuro = 1 then 0 else coalesce(c.adicional, 0) end as cuota_adicional_vig,
       case when cs.es_futuro = 1 then 0 else coalesce(c.sobretasa, 0) end as cuota_sobretasa_vig,
       0 as sobretasa0275_vig,

       -- TODO: datos de giro de la simulacion, deberian estar actualizados en la base de datos
       case when cs.es_futuro = 1 then 0 else coalesce(cb.cuota_comparacion, 0) end as cuota_comparacion,
       coalesce(cb.cuota_base, 0) as cuota_base
       /*
       case when cnt.bam_aplica = 1 then 4 else 1 end ind_cuota_base, -- falta caso 2 (ficticia)
       -- round(round(coalesce(cct.cuota2, 0) * coalesce(cab.factor_actualizacion, 1))
       --     * coalesce(cam.factor_actualizacion, 1)) cuota_ant,
       case when cnt.es_futuro = 1 then 0 else coalesce(cct.cuota2, 0) end as cuota_anterior,
       case when cnt.es_futuro = 1 then '0' else coalesce(cct.cuota2_concepto, '0') end as concepto_ant,
       -- round(coalesce(cnt.cuota_neta1, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_neta1,
       coalesce(cnt.cuota_neta1, 0) as cuota_neta1,
       -- round(coalesce(cnt.cuota_adicional, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_adicional1,
       coalesce(cnt.cuota_adicional1, 0) as cuota_adicional1,
       -- round(coalesce(cnt.cuota_sobretasa, 0) * coalesce(cam.factor_actualizacion, 1)) sobretasa1,
       coalesce(cnt.cuota_sobretasa1, 0) as sobretasa1,
       -- round(coalesce(cnt.cuota_sin_alza_gradual, 0) * coalesce(cam.factor_actualizacion, 1)) sin_alza_gradual1,
       coalesce(cnt.cuota_sin_alza_gradual, 0) as sin_alza_gradual1,
       -- round(coalesce(cnt.cuota1, 0) * coalesce(cam.factor_actualizacion, 1)) cuota1,
       coalesce(cnt.cuota1, 0) as cuota1,
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc, '0') concepto1,
       -- round(coalesce(cnt.cuota_neta2, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_neta2,
       coalesce(cnt.cuota_neta2, 0) as cuota_neta2,
       -- round(coalesce(cnt.cuota_adicional, 0) * coalesce(cam.factor_actualizacion, 1)) cuota_adicional2,
       coalesce(cnt.cuota_adicional2, 0) as cuota_adicional2, 
       -- round(coalesce(cnt.cuota_sobretasa, 0) * coalesce(cam.factor_actualizacion, 1)) sobretasa2,
       coalesce(cnt.cuota_sobretasa2, 0) as sobretasa2,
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
       */
  from avaluo30.v_ultima_simulacion s
  -- join av30_proceso.proceso sav -- proceso avaluo
  --       on sav.id = sco.id_avaluo
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_proceso = s.id_catastro
       -- and p.ano_vigencia_desde < eac.ano
       and p.cod_comuna = '01101'
  join av30_catastro.cuota c -- cuota
        on c.id_proceso = s.id_catastro
       and c.rol = p.rol
       and c.num_cuota = 1 -- Ojo, deberia ser 2, deberia generalizarse
  -- join av30_simulacion.predio_avaluo a
  --       on a.id_proceso = s.id_avaluo
  --      and a.rol = p.rol
  join av30_simulacion.cuota_base cb      -- simulacion
        on cb.id_proceso = s.id
       and cb.rol = p.rol
  join av30_simulacion.cuota_semestral cs -- contribuciones simulacion
        on cs.id_proceso = s.id
       and cs.rol = p.rol
       and cs.cuota = 1
  -- left join av30_simulacion.predio_avaluo_exento e
  --       on e.id_proceso = s.id_avaluo
  --      and e.rol = p.rol
/*
  left join avaluo20.contribucion cct -- contribuciones catastro (vigente)
        on cct.id_proceso = sco.id_catastro
       and cct.rol = pre.rol
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.destino des 
        on des.cod_destino = pre.cod_destino
*/
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  left join av30_general.cambio_moneda ipc1 -- cambio moneda desde eac vigente a eac destino
        on ipc1.moneda1 = eab.moneda
       and ipc1.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc2 -- cambio moneda desde eac destino a moneda actual
        on ipc2.moneda1 = eac.moneda
       and ipc2.moneda2 = s.moneda_simulacion
  /*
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
*/
 order by
       p.cod_comuna,
       p.manzana,
       p.num_predio
/*       ) t

  into outfile 'export/sim/brmaecontot.csv' 

fields terminated by '|' 
 lines terminated by '\n'
*/
;
