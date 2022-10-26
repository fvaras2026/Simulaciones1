select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac',
       'cod_destino',
       'inicio_vigencia',
       'fin_vigencia',
       'ubicacion',
       'avaluo_total',
       'avaluo_exento',
       'tipo_exencion',
       'avaluo_terreno',
       'avaluo_construccion',
       'exencion_1',
       'exencion_2',
       'fin_exencion_1',
       'fin_exencion_2',
       'grupo_comunal',
       'ind_otro', -- otro1, otro2, otro3, otro4, tamano 8, al parecer campos se separan con espacios
       'es_bien_comun',
       'tiene_bien_comun',
       'es_padre',
       'eac_padre',
       'rol_cnp_padre', -- separador ' ' entre componentes, un ' ' al final
       'num_hijos',
       /*
       'unidades_bien_comun_1',
       'unidades_bien_comun_2',
       'tipo_anulacion_sobretasa',
       'avaluo_global',
       'avaluo_global_anterior',
       'area_homogenea',
       'ind_abandono',
       'periodo_inicio_sobretasa',
       'periodo_fin_sobretasa',
       'porcentaje_exencion_1',
       'porcentaje_exencion_2',
       'piso_maximo',
       */
       'marca_declaracion_municipal'
       -- 'superficie'

 union all

select pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       lpad(pre.eac_base, 2, '0') eac,
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(pre.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(pre.cod_ubicacion, ' '),
       coalesce(pre.avaluo_total, 0) avaluo_total,
       coalesce(pre.avaluo_exento, 0) avaluo_exento,
       case tipo_avaluo_exento when ''      then 0
                               when 'FCTR1' then 1
                               when 'FCTR2' then 2
                               else              3
       end,
       coalesce(pre.avaluo_terreno_partes, pre.avaluo_terreno, 0) avaluo_terreno,
       coalesce(pre.avaluo_construccion_partes, pre.avaluo_construccion, 0) avaluo_construccion,
       coalesce(pre.cod_exencion1, '0'),
       coalesce(pre.cod_exencion2, '0'),
       coalesce(pre.ano_exencion1, 0),
       coalesce(pre.ano_exencion2, 0),
       coalesce(cgc.cod_grupo_comunal, '0'),
       coalesce(pre.otro, ' '),
       case when pre.tipo = 'BC' then 'S' else 'N' end,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       coalesce(pre.eac_base, ' '),
       coalesce(pre.rol_padre, '0'),
       coalesce(pre.num_partes, 0),
       /*
       lpad(cast(pre.avaluo_total - pre.avaluo_exento as char), 15, '0'),
       lpad(cast(round(round(pre.avaluo_exento * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            15, '0'),
       lpad(cast(pre.avaluo_total as char), 15, '0'),
       lpad(cast(pre.avaluo_exento as char), 15, '0'),
       lpad(cast(pre.avaluo_total - prc.avaluo_exento as char), 15, '0'),
       lpad(cast(coalesce(cct.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa_0275, 0) as char), 13, '0'),
       lpad(cast(cnt.cuota_comparacion as char), 13, '0'),
       lpad(cast(cnt.cuota_base as char), 13, '0'),
       case when cnt.bam_aplica = 1 then 3 else 1 end, -- falta caso 2 (ficticia)
       lpad(cast(round(round(coalesce(cct.cuota2, 0) * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            13, '0'),
       coalesce(cct.cuota2_concepto, ' '),
       lpad(cast(coalesce(cnt.cuota_neta1, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc),
       lpad(cast(coalesce(cnt.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota2, 0) as char), 13, '0'),
       coalesce(cnt.cuota2_concepto, cnt.cuota2_concepto_calc),
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.cod_ubicacion, ' '),
       lpad(cast(coalesce(pre.ano_exencion, 0) as char), 4, '0'),
       lpad(cast(sco.simulacion as char), 2, '0'),
       case when pre.es_sne = 1 then 'S' else 'N' end,
       case when min(lcc.num_linea) is null then 'N' else 'S' end,
       case when e1.cod_exencion is null and e2.cod_exencion is null then 'N' else 'S' end,
       case when pre.ano_vigencia_desde >= eac.ano then 'S' else 'N' end,
       pre.cod_ah,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       ' ',
       pre.eac_base,
       lpad(coalesce(prc.cod_ah, ''), 6, ' '),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       lpad(coalesce(pre.cod_exencion1, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion1, 0) as char), 4, '0'),
       lpad(coalesce(pre.cod_exencion2, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion2, 0) as char), 4, '0'),
       lpad(coalesce(prc.rut_propietario_num, ''), 8, ' '),
       lpad(coalesce(prc.rut_propietario_dv, ''), 1, ' '),
       pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp,
       */
       '---' marca_municipal
       
  from avaluo20.v_ultima_simulacion s
  -- from avaluo20.proceso s
  join avaluo20.eac 
        on eac.eac = s.eac
  join avaluo20.predio pre -- predio anterior (catastro)
        on pre.id_proceso = s.id_catastro
  left join avaluo20.comuna cmn 
        on cmn.cod_comuna = pre.cod_comuna
  left join avaluo20.direccion_regional dr 
        on dr.cod_direccion_regional = cmn.cod_direccion_regional
  left join avaluo20.comuna_grupo_comunal cgc
        on cgc.id_proceso = pre.id_proceso
       and cgc.cod_comuna = pre.cod_comuna
  left join avaluo20.destino des 
        on des.cod_destino = pre.cod_destino
  left join avaluo20.eac eab
        on eab.eac = pre.eac_base
  left join avaluo20.cambio_moneda cab -- cambio moneda desde eac vigente a eac destino
        on cab.moneda1 = eab.moneda
       and cab.moneda2 = eac.moneda
  left join avaluo20.cambio_moneda cam -- cambio moneda desde eac destino a moneda actual
        on cam.moneda1 = eac.moneda
       and cam.moneda2 = s.moneda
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

 -- where sco.id = 334
 limit 20

 /*
 group by pre.cod_comuna,
       pre.manzana,
       pre.num_predio,       
       lpad(cast(prc.avaluo_total as char), 15, '0'),
       lpad(cast(prc.avaluo_exento as char), 15, '0'),
       lpad(cast(prc.avaluo_total - prc.avaluo_exento as char), 15, '0'),
       lpad(cast(round(round(prc.avaluo_exento * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            15, '0'),
       lpad(cast(pre.avaluo_total as char), 15, '0'),
       lpad(cast(pre.avaluo_exento as char), 15, '0'),
       lpad(cast(pre.avaluo_total - prc.avaluo_exento as char), 15, '0'),
       lpad(cast(coalesce(cct.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cct.cuota_sobretasa_0275, 0) as char), 13, '0'),
       lpad(cast(cnt.cuota_comparacion as char), 13, '0'),
       lpad(cast(cnt.cuota_base as char), 13, '0'),
       case when cnt.bam_aplica = 1 then 3 else 1 end, -- falta caso 2 (ficticia)
       lpad(cast(round(round(coalesce(cct.cuota2, 0) * coalesce(cab.factor_actualizacion, 1))
                       * coalesce(cam.factor_actualizacion, 1)) as char),
            13, '0'),
       coalesce(cct.cuota2_concepto, ' '),
       lpad(cast(coalesce(cnt.cuota_neta1, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       coalesce(cnt.cuota1_concepto, cnt.cuota1_concepto_calc),
       lpad(cast(coalesce(cnt.cuota_neta2, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_adicional, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sobretasa, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota_sin_benef_alza_gradual, 0) as char), 13, '0'),
       lpad(cast(coalesce(cnt.cuota2, 0) as char), 13, '0'),
       coalesce(cnt.cuota2_concepto, cnt.cuota2_concepto_calc),
       coalesce(pre.cod_destino, ' '),
       coalesce(pre.cod_ubicacion, ' '),
       lpad(cast(coalesce(pre.ano_exencion, 0) as char), 4, '0'),
       lpad(cast(sco.simulacion as char), 2, '0'),
       case when pre.es_sne = 1 then 'S' else 'N' end,
       case when e1.cod_exencion is null and e2.cod_exencion is null then 'N' else 'S' end,
       pre.cod_ah,
       case when pre.tiene_bien_comun = 1 then 'S' else 'N' end,
       case when pre.tipo = 'RP' then 'S' else 'N' end,
       pre.eac_base,
       lpad(coalesce(prc.cod_ah, ''), 6, ' '),
       lpad(cast(coalesce(cnt.cuota1, 0) as char), 13, '0'),
       lpad(coalesce(pre.cod_exencion1, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion1, 0) as char), 4, '0'),
       lpad(coalesce(pre.cod_exencion2, ''), 3, '0'),
       lpad(cast(coalesce(pre.ano_exencion2, 0) as char), 4, '0'),
       lpad(coalesce(prc.rut_propietario_num, ''), 8, ' '),
       lpad(coalesce(prc.rut_propietario_dv, ''), 1, ' '),
       pre.cod_comuna_cnp,
       pre.manzana_cnp,
       pre.num_predio_cnp
       */

  -- into outfile 'export/brmaecontot.csv' 

  -- into outfile 'export/brmaecontot_sim0_dep2022.csv' 
  -- into outfile 'export/brmaecontot_sim1_dep2023.csv' 
  -- into outfile 'export/brmaecontot_sim2_dep2023_sin_ff.csv'
  -- into outfile 'export/brmaecontot_sim3_dep2023_ajter_07.csv' 
  into outfile 'export/brmaepreeac.csv' 
fields terminated by '|' 
 lines terminated by '\n';
