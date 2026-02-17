SQL_EXPORT_MAEBCM = r'''
select 'eac',
       'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac_bc',
       'comuna_cnp_bc',
       'manzana_cnp_bc',
       'predio_cnp_bc',
       'rol_cnp_bc',
       'pos',
       'factor_prorrateo'
 union all
select *
  from (
select s.eac,
       p.cod_comuna_cnp comuna,
       p.manzana_cnp manzana,
       p.num_predio_cnp predio,
       s.eac eac_bc,
       pb.cod_comuna_cnp comuna_bc,
       pb.manzana_cnp manzana_bc,
       pb.num_predio_cnp predio_bc,
       pb.rol rol_bc,
       1 as posicion, -- TODO: numerar los bienes comunes en av30_catastro.predio!
       bc.factor_prorrateo
  from av30_proceso.proceso s
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
       and p.rol = bc.rol_predio 
       and p.tiene_bien_comun = 1
  join av30_catastro.predio pb
        on pb.id_catastro = s.id_catastro
       and pb.rol = bc.rol_bien_comun
       and pb.tipo = 'BC'
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.rol,
       pb.rol
       ) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_MAECONTOT = r'''
select 'comuna_actual',
       'manzana_actual',
       'predio_actual',
       'pre_avl_total',
       'pre_avl_exento',
       'pre_avl_afecto',
       'pre_avl_exento_ajustado', -- igual a pre_avl_exento, a menos que la exencion venza el anho de la simulacion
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
       'contribucion_bam',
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
select p.cod_comuna,
       p.manzana,
       p.num_predio,
       case when p.ano_vigencia_desde >= eac.ano 
           then 0 
           else round(coalesce(p.avaluo, 0) * coalesce(ipc1.factor_actualizacion, 1)) 
       end as avaluo_vig,
       case when p.ano_vigencia_desde >= eac.ano 
           then 0 
           else least(round(coalesce(p.avaluo_exento_dw, 0) * coalesce(ipc_ex.factor_actualizacion, 1)),
                      round(coalesce(p.avaluo, 0) * coalesce(ipc1.factor_actualizacion, 1)))
       end as avaluo_exento_vig,
       case when p.ano_vigencia_desde >= eac.ano 
           then 0 
           else greatest(
                round(coalesce(p.avaluo, 0) * coalesce(ipc1.factor_actualizacion, 1)) 
                - round(coalesce(p.avaluo_exento_dw, 0) * coalesce(ipc_ex.factor_actualizacion, 1)),
                0)
       end as avaluo_afecto_vig,
       -- esta columna es el avaluo exento ajustado, evalua si la exencion sigye siendo valida para esta simulacion, 
       -- de lo contrario la descarta y usa la de destino, u otra mejor si hubiese
       case when p.ano_vigencia_desde >= eac.ano 
           then 0 
           else least(round(coalesce(p.avaluo, 0) * coalesce(ipc1.factor_actualizacion, 1)),
                      case when pae.rol is not null 
                             then round(coalesce(pae.avaluo_exento, 0) * coalesce(ipc1.factor_actualizacion, 1))
                             else round(coalesce(p.avaluo_exento_dw, 0) * coalesce(ipc_ex.factor_actualizacion, 1))
                      end
                )
       end as avaluo_exento_vig_ajust,
       coalesce(a.avaluo, 0) as avaluo_sim,
       coalesce(e.avaluo_exento, 0) as avaluo_exento_sim,
       coalesce(a.avaluo, 0) - coalesce(e.avaluo_exento, 0) as avaluo_afecto_sim,
       -- TODO: revisar, falta IPC, supongo que deberia agregarse!
       case when p.ano_vigencia_desde >= eac.ano or c.total < pp.cuota_vigente_minima * coalesce(ipc3.factor_actualizacion, 1)
            then 0 
            else coalesce(c.neta, 0) 
       end as cuota_neta_vig,
       case when p.ano_vigencia_desde >= eac.ano or c.total < pp.cuota_vigente_minima * coalesce(ipc3.factor_actualizacion, 1)
            then 0 
            else coalesce(c.adicional, 0) 
       end as cuota_adicional_vig,
       case when p.ano_vigencia_desde >= eac.ano or c.total < pp.cuota_vigente_minima * coalesce(ipc3.factor_actualizacion, 1)
            then 0 
            else coalesce(c.sobretasa, 0) 
       end as cuota_sobretasa_vig,
       0 as sobretasa0275_vig,
       -- TODO: datos de giro de la simulacion, deberian estar actualizados en la base de datos
       case when p.ano_vigencia_desde >= eac.ano then 0 else coalesce(cb.cuota_comparacion, 0) end as cuota_comparacion,
       coalesce(cb.cuota_base, 0) as cuota_base,
       case when cs1.bam_aplica = 1 then 3 else 1 end ind_cuota_base, -- falta caso 2 (ficticia)
       case when p.ano_vigencia_desde >= eac.ano
              -- or round(round(coalesce(c.total, 0) * coalesce(ipc1.factor_actualizacion, 1)) * coalesce(ipc2.factor_actualizacion, 1)) <= 2734
              -- TODO: multiplicar c.total por IPC entre moneda_giro_vigente y moneda_simulacion
              -- TODO: reemplazar 2734 por parametro, actualizado por IPC
              -- or coalesce(c.total, 0) <= 2734
              or coalesce(c.total, 0) <= 0 -- por ahora, no hay valor minimo en SNE 2025
            then 0 
            -- else round(round(coalesce(c.total, 0) * coalesce(ipc1.factor_actualizacion, 1)) * coalesce(ipc2.factor_actualizacion, 1))
              -- TODO: multiplicar por IPC entre moneda_giro_vigente y moneda_simulacion
            else c.total
       end as cuota_vig,
       case when p.ano_vigencia_desde >= eac.ano
           then '0' 
           else '1' -- TODO: recuperar concepto!
       end as concepto_vig,
       coalesce(cs1.neta, 0) as neta1,
       coalesce(cs1.adicional, 0) as adicional1,
       coalesce(cs1.sobretasa, 0) as sobretasa1,
       coalesce(cs1.sin_alza_gradual, 0) as sin_alza_gradual1,
       coalesce(cs1.total, 0) as cuota1,
       coalesce(cs1.concepto, 0) as concepto1,
       coalesce(cs2.neta, 0) as neta2,
       coalesce(cs2.adicional, 0) as adicional2,
       coalesce(cs2.sobretasa, 0) as sobretasa2,
       coalesce(cs2.sin_alza_gradual, 0) as sin_alza_gradual2,
       coalesce(cs2.total, 0) as cuota2,
       coalesce(cs2.concepto, 0) as concepto2,
       coalesce(p.cod_destino, ' ') destino,
       coalesce(ps.cod_ubicacion, p.cod_ubicacion, ' ') ubicacion,
       coalesce(pef.ano_exencion, ' ') ano_exencion,
       lpad(cast(cast(s.simulacion as unsigned) as char), 2, '0') simulacion,
       -- case when coalesce(p.es_sne, 0) = 1 then 'S' else 'N' end es_sne,
       case when p.tipo_sne = 'PA'  then 'A'
            when p.tipo_sne = 'PL'  then 'P'
            when p.tipo_sne = 'SNE' then 'S'
            else                         'N' 
       end tipo_sne,
       -- TODO: ver afecto_coef_comercial!
       -- case when coalesce(pse.afecto_coef_comercial, 0) = 1 then 'S' else 'N' end afecto_coef_comercial,
       'S',
       case when dfl.codigo is null then 'N' else 'S' end es_dfl2,
       case when (p.ano_vigencia_desde > eac.ano and pp.es_simulacion0 = 0) or p.ano_vigencia_desde >= eac.ano then 'S' else 'N' end as vigencia_futura,
       coalesce(lts.cod_ah, ' ') area_homogenea,
       case when p.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when p.tipo = 'RP' then 'S' else 'N' end es_padre,       
       coalesce(car.tipo_carta, '') tipo_carta,
       p.eac_base eac_origen,
       coalesce(lt.cod_ah, '') area_homogenea_vig,
       case when cs1.bam_aplica = 1 then coalesce(cs1.total, 0) else 0 end as contrib_bam,
       coalesce(lpad(pe1.cod_exencion, 3, '0'), ' ') exencion1,
       coalesce(pe1.ano_exencion, ' ') fin_exencion1,
       coalesce(lpad(pe2.cod_exencion, 3, '0'), ' ') exencion2,
       coalesce(pe2.ano_exencion, ' ') fin_exencion2,
       lpad(coalesce(p.rut_propietario_num, ' '), 8, ' ') rut_propietario,
       lpad(coalesce(p.rut_propietario_dv, ' '), 1, ' ') dv_propietario,
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp
  from av30_proceso.proceso s
  left join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
  join av30_proceso.eac 
        on eac.eac = s.eac
  join av30_catastro.predio p -- predio catastro
        on p.id_catastro = s.id_catastro
       and p.tipo in ('Ri', 'RP') 
       -- and p.ano_vigencia_desde < eac.ano
  join av30_simulacion.predio ps -- predio simulacion
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol 
  left join av30_catastro_ext.predio_avaluo_exento pae
        on pae.id_catastro = s.id_catastro
       and pae.rol = p.rol
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo 
       and e.rol = p.rol 
  left join av30_simulacion.cuota_base cb -- simulacion
        on cb.id_proceso = s.id
       and cb.rol = p.rol
  left join av30_simulacion.cuota_semestral cs1 -- contribuciones simulacion
        on cs1.id_proceso = s.id
       and cs1.rol = p.rol
       and cs1.cuota = 1
  left join av30_catastro_ext.predio_terreno pt
        on pt.id_catastro = s.id_catastro
       and pt.rol = p.rol
  left join av30_catastro.linea lt
        on lt.id_catastro = s.id_catastro 
       and lt.rol = pt.rol_superficie_maxima 
       and lt.tipo_terreno = 1
       and lt.num_linea = pt.num_linea_superficie_maxima 
  left join av30_simulacion.linea lts
        on lts.id_proceso = s.id_avaluo 
       and lts.rol = pt.rol_superficie_maxima 
       and lts.tipo_terreno = 1
       and lts.num_linea = pt.num_linea_superficie_maxima 
  left join av30_simulacion.carta car
        on car.id_proceso = s.id
       and car.rol = p.rol
  -- left join av30_general.rol_cambio_comuna rcc 
  --       on rcc.rol_cnp = p.rol
  left join av30_catastro.catastro_cuota cc -- cuota
        on cc.id_catastro = s.id_catastro
       and cc.activo = 1 
  left join av30_catastro.cuota c -- cuota
        on c.id_catastro_cuota = cc.id
       -- and c.rol = coalesce(rcc.rol_actual, p.rol)
       and c.rol = p.rol
       and c.num_cuota = 1 -- Ojo, deberia ser 2, deberia generalizarse
  left join av30_simulacion.cuota_semestral cs2 -- contribuciones simulacion
        on cs2.id_proceso = s.id
       and cs2.rol = p.rol
       and cs2.cuota = 2
  left join av30_simulacion.predio_exencion_factor pef 
        on pef.id_proceso = s.id
       and pef.rol = p.rol 
  left join av30_catastro.predio_exencion pe1
        on pe1.id_catastro = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_catastro = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  left join av30_proceso.eac eab
        on eab.eac = p.eac_base
  left join av30_general.cambio_moneda ipc1 -- cambio moneda desde eac vigente a eac destino
        on ipc1.moneda1 = eab.moneda
       and ipc1.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc_ex 
        on ipc_ex.moneda1 = coalesce(p.moneda_avaluo_exento_dw, eab.moneda)
       and ipc_ex.moneda2 = eac.moneda
  left join av30_general.cambio_moneda ipc2 -- cambio moneda desde eac destino a moneda actual
        on ipc2.moneda1 = eac.moneda
       and ipc2.moneda2 = pp.moneda_simulacion
  left join av30_general.cambio_moneda ipc3 -- cambio moneda desde eac destino a moneda actual
        on ipc3.moneda1 = pp.moneda_cuota_vigente_minima
       and ipc3.moneda2 = pp.moneda_simulacion
  -- left join av30_general.exencion dfl
  left join av30_param_predio.exencion dfl
        on dfl.id_param = s.id_param_exencion
       and dfl.tipo = 'P' 
       and dfl.codigo = pef.cod_exencion
       and dfl.exencion_dfl2 = 1
       and pef.ano_exencion > eac.ano 
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.cod_comuna,
       p.manzana,
       p.num_predio
       ) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_MAELINPRE = r'''
select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac',
       'tipo_linea',
       'num_linea',
       'avaluo',
       'clase_construccion',
       'calidad_construccion',
       'ano_construccion',
       'superficie_volumen',
       'piso',
       'coef_guia_comercial',
       'coef_corrector_comercial',
       'coef_otro',
       'coef_depreciacion',
       'destino',
       'condicion_especial',
       'estado_conservacion',
       'superficie_terreno',
       'tipo_linea_terreno', -- S/T
       'cod_sector_comunal',
       'cod_exencion',
       'cod_suelo_agricola',
       'coef_guia',
       'coef_corrector',
       'frente',
       'fondo',
       'ind_geometria',
       'coef_uso_exclusivo',
       'area_homogenea',
       'coef_superficie',
       'coef_frente_fondo',
       'coef_altura',
       'coef_factor_excepcional',
       'cod_factor_excepcional'
 union all
select *
  from (
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       coalesce(p.eac_base, '') eac,
       case when l.tipo_terreno = 1 then 'T'
            when l.tipo_construccion = 1 then 'C'
            else ' '
       end tipo_linea,
       l.num_linea,
       coalesce(l.avaluo, 0) avaluo,
       coalesce(l.cod_clase, ' ') clase,
       coalesce(l.calidad, 0) calidad,
       coalesce(l.ano_construccion, 0) ano_construccion,
       case when l.tipo_construccion = 1 then coalesce(l.superficie, 0.00) else 0.00 end superficie_construccion, -- TODO: revisar!
       coalesce(l.numero_piso, 0) pisos,
       coalesce(l.factor_guia_comercial, 1.00) coef_guia_comercial,
       coalesce(l.factor_corrector_comercial, 1.00) coef_corrector_comercial,
       coalesce(l.factor_otros, 1.00) coef_otros,
       coalesce(l.factor_depreciacion, 1.000) coef_depreciacion,
       coalesce(l.cod_destino, ' ') destino,
       coalesce(l.cod_condicion, ' ') condicion_especial,
       ' ' estado_conservacion, -- TODO: revisar!
       case when l.tipo_terreno = 1 then coalesce(l.superficie, 0.00) else 0.00 end superficie_terreno, -- TODO: revisar!
       'S' tipo_linea_terreno, -- TODO: revisar!
       0 cod_sector_comunal, -- TODO: revisar!
       0 cod_exencion, -- TODO: revisar!
       ' ' cod_suelo_agricola, -- TODO: revisar!
       coalesce(l.factor_guia_terreno, 1.00) coef_guia_terreno,
       coalesce(l.factor_corrector_terreno, 1.00) coef_corrector_terreno,
       coalesce(l.frente, 0.00) frente,
       coalesce(l.fondo, 0) fondo,
       ' ' ind_geometria, -- TODO: revisar!
       0.00 coef_uso_exclusivo, -- TODO: revisar!
       coalesce(l.cod_ah, ' ') area_homogenea,
       coalesce(l.factor_superficie, 1.00) coef_superficie,
       coalesce(l.factor_frente_fondo, 1.00) coef_frente_fondo,
       coalesce(l.factor_altura, 1.00) coef_altura,
       coalesce(l.factor_excepcion, 1.00) coef_excepcion,
       coalesce(l.cod_excepcion, ' ') cod_excepcion
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       l.tipo,
       l.num_linea
       ) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_MAEPREEAC = r'''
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
       'grupo_comunas',
       'ind_otro', -- otro1, otro2, otro3, otro4, tamano 8, al parecer campos se separan con espacios
       'es_bien_comun',
       'tiene_bien_comun',
       'es_padre',
       'eac_padre',
       'comuna_cnp_padre',
       'manzana_cnp_padre',
       'predio_cnp_padre',
       'num_hijos',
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
       'marca_declaracion_municipal'
       -- 'superficie'
 union all
select *
  from (
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       coalesce(p.eac_base, ' ') eac,
       coalesce(p.cod_destino, ' ') destino,
       coalesce(p.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(p.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(p.cod_ubicacion, ' ') ubicacion,
       coalesce(p.avaluo, 0) avaluo_total,
       coalesce(p.avaluo_exento_dw, 0) avaluo_exento,
       -- TODO: registra tipo avaluo exento catastro, si es que tiene sentido
       case when p.moneda_avaluo_exento_dw is null then '' else 'M' end as tipo_avaluo_exento,
       coalesce(p.avaluo_terreno, 0) avaluo_terreno,
       coalesce(p.avaluo_construccion, 0) avaluo_construccion,
       coalesce(lpad(pe1.cod_exencion, 3, '0'), ' ') exencion1,
       coalesce(lpad(pe2.cod_exencion, 3, '0'), ' ') exencion2,
       coalesce(pe1.ano_exencion, ' ') fin_exencion1,
       coalesce(pe2.ano_exencion, ' ') fin_exencion2,
       coalesce(cgc.cod_grupo_comunas, '0') grupo_comunas,
       coalesce(p.otro, ' ') otro,
       case when p.tipo = 'BC' then 'S' else 'N' end es_bien_comun,
       case when p.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when p.tipo = 'RP' then 'S' else 'N' end es_padre,
       coalesce(p.eac_base, ' ') eac_base,
       coalesce(substr(p.rol_padre, 1, 5), '0') comuna_padre,
       coalesce(substr(p.rol_padre, 6, 5), '0') manzana_padre,
       coalesce(substr(p.rol_padre, 11, 5), '0') predio_padre,
       coalesce(pe.num_partes, 0) num_partes,
       -- TODO: registrar unidades bc1 y bc2, si tiene comun
       0 as unidades_bc1,
       0 as unidades_bc2,
       coalesce(p.anulacion_sobretasa, ' ') anulacion_sobretasa,
       coalesce(p.avaluo_global, 0) avaluo_global,
       coalesce(p.avaluo_global, 0) avaluo_global_vig, -- ?
       coalesce(lt.cod_ah, ' ') ah,
       coalesce(p.tipo_abandono, ' ') tipo_abandono,
       coalesce(p.inicio_sobretasa, 0) inicio_sobretasa,
       coalesce(p.fin_periodo, 0) fin_sobretasa,
       round(coalesce(pe1.factor_exencion * 100, 0), 2) factor_exencion1,
       round(coalesce(pe2.factor_exencion * 100, 0), 2) factor_exencion2,
       coalesce(p.piso_maximo, 0) piso,
       '---' marca_municipal
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  left join av30_catastro_ext.predio pe
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro_ext.predio_terreno pt
        on pt.id_catastro = s.id_catastro
       and pt.rol = p.rol
  left join av30_catastro.linea lt
        on lt.id_catastro = s.id_catastro 
       and lt.rol = pt.rol_superficie_maxima 
       and lt.tipo_terreno = 1
       and lt.num_linea = pt.num_linea_superficie_maxima 
  left join av30_catastro.predio_exencion pe1
        on pe1.id_catastro = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_catastro = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  left join av30_param_construccion.factor_construccion_grupo_comunas cgc
        on cgc.id_param = s.id_param_factor_construccion 
       and cgc.cod_comuna = p.cod_comuna
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp
       ) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_SIMLINPRE = r'''
select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac',
       'tipo_linea',
       'num_linea',
       'avaluo',
       'clase_construccion',
       'calidad_construccion',
       'ano_construccion',
       'superficie_volumen',
       'piso_maximo',
       'coef_guia_comercial',
       'coef_corrector_comercial',
       'coef_otro',
       'coef_depreciacion',
       'coef_construccion_altura',
       'destino',
       'condicion_especial',
       'estado_conservacion',
       'superficie_terreno',
       'tipo_linea_terreno', -- S/T
       'cod_sector_comunal',
       'cod_exencion',
       'cod_suelo_agricola',
       'coef_guia',
       'coef_corrector',
       'frente',
       'fondo',
       'ind_geometria',
       'coef_uso_exclusivo',
       'area_homogenea',
       'coef_superficie',
       'coef_frente_fondo',
       'coef_altura',
       'coef_factor_excepcional',
       'cod_factor_excepcional'
 union all
select *
  from (
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       coalesce(p.eac_base, '') eac,
       case when l.tipo_terreno = 1 then 'T'
            when l.tipo_construccion = 1 then 'C'
            else ''
       end tipo_linea,
       l.num_linea,
       coalesce(a.avaluo, 0) avaluo,
       coalesce(l.cod_clase, '') clase,
       coalesce(l.calidad, 0) calidad,
       coalesce(l.ano_construccion, 0) ano_construccion,
       case when l.tipo_construccion = 1 then coalesce(a.superficie, l.superficie, 0) else 0 end superficie_construccion, -- TODO: revisar!
       coalesce(pm.piso_maximo, '') piso_maximo,
       case when l.tipo_construccion = 0 then '' else coalesce(lc.factor_guia_comercial, 1.00) end coef_guia_comercial,
       case when l.tipo_construccion = 0 then '' else coalesce(lc.factor_corrector_comercial, 1.00) end coef_corrector_comercial,
       case when l.tipo_construccion = 0 then '' else coalesce(lc.factor_otros, 1.00) end coef_otros,
       case when l.tipo_construccion = 0 then '' else coalesce(lc.factor_depreciacion, 1.000) end coef_depreciacion,
       case when l.tipo_construccion = 0 then '' else coalesce(lc.factor_construccion_altura, 1.000) end coef_construccion_altura,
       coalesce(l.cod_destino, '') destino,
       case when l.tipo_construccion = 0 then '' else coalesce(l.cod_condicion, '') end condicion_especial,
       '' estado_conservacion, -- TODO: revisar!
       case when l.tipo_terreno = 1 then coalesce(a.superficie, l.superficie, 0.00) else 0.00 end superficie_terreno, -- TODO: revisar!
       'S' tipo_linea_terreno, -- TODO: revisar!
       coalesce(l.sector, ''),
       coalesce(l.cod_exencion, ''), -- TODO: revisar!
       '' cod_suelo_agricola, -- TODO: revisar!
       case when l.tipo_terreno = 0 then '' else coalesce(lt.factor_guia_terreno, 1.00) end coef_guia_terreno,
       case when l.tipo_terreno = 0 then '' else coalesce(lt.factor_corrector_terreno, 1.00) end coef_corrector_terreno,
       case when l.tipo_terreno = 0 then '' else coalesce(l.frente, 0.00) end frente,
       case when l.tipo_terreno = 0 then '' else coalesce(l.fondo, 0) end fondo,
       '' ind_geometria, -- TODO: revisar!
       0.00 coef_uso_exclusivo, -- TODO: revisar!
       coalesce(ls.cod_ah, l.cod_ah, '') area_homogenea,
       case when l.tipo_terreno = 0 then '' else coalesce(lt.factor_superficie, 1.00) end coef_superficie,
       case when l.tipo_terreno = 0 then '' else coalesce(lt.factor_frente_fondo, 1.00) end coef_frente_fondo,
       case when l.tipo_terreno = 0 then '' else coalesce(lt.factor_altura, 1.00) end coef_altura,
       case when l.tipo_terreno = 0 then '' else coalesce(lt.factor_excepcion, 1.00) end coef_excepcion,
       coalesce(ls.cod_excepcion, '') cod_excepcion
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_catastro.linea l
        on l.id_catastro = s.id_catastro
       and l.rol = p.rol
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo
       and ls.rol = p.rol
       and ls.tipo = l.tipo
       and ls.num_linea = l.num_linea
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = s.id_catastro 
       and pm.rol = p.rol
  left join av30_simulacion.linea_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
       and a.tipo = l.tipo
       and a.num_linea = l.num_linea
  left join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo
       and lc.rol = p.rol
       and l.tipo_construccion = 1
       and lc.num_linea = l.num_linea
  left join av30_simulacion.linea_terreno lt
        on lt.id_proceso = s.id_avaluo
       and lt.rol = p.rol
       and l.tipo_terreno = 1
       and lt.num_linea = l.num_linea
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       l.tipo,
       l.num_linea
       ) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''

SQL_EXPORT_SIMPREEAC = r'''
select 'comuna_cnp',
       'manzana_cnp',
       'predio_cnp',
       'eac',
       'cod_destino',
       'inicio_vigencia',
       'fin_vigencia',
       'ubicacion',
       'coef_rebaja_camino',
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
       'comuna_cnp_padre',
       'manzana_cnp_padre',
       'predio_cnp_padre',
       'num_hijos',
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
       'marca_declaracion_municipal'
       -- 'superficie'
 union all
select *
  from (
select p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp,
       coalesce(p.eac_base, ' ') eac,
       coalesce(p.cod_destino, ' ') destino,
       coalesce(p.ano_vigencia_desde * 10 + 1, 0) vigencia_desde, -- TODO: revisar semestre!
       coalesce(p.ano_vigencia_hasta * 10 + 1, 0) vigencia_hasta,
       coalesce(ps.cod_ubicacion, p.cod_ubicacion, ' ') ubicacion,
       coalesce(frc.factor, ' ') coef_rebaja_camino,
       coalesce(a.avaluo, 0) avaluo_total,
       coalesce(e.avaluo_exento, 0) avaluo_exento,
       case e.tipo_avaluo_exento when ''      then 0
                                 when 'FCTR1' then 1
                                 when 'FCTR2' then 2
                                 else              3
       end tipo_exencion,
       coalesce(a.avaluo_terreno, 0) avaluo_terreno,
       coalesce(a.avaluo_construccion, 0) avaluo_construccion,
       coalesce(pe1.cod_exencion, '0') cod_exencion1,
       coalesce(pe2.cod_exencion, '0') cod_exencion2,
       coalesce(pe1.ano_exencion, 0) ano_exencion1,
       coalesce(pe2.ano_exencion, 0) ano_exencion2,
       coalesce(cgc.cod_grupo_comunas, '0') grupo_comunas,
       coalesce(p.otro, ' ') otro,
       case when p.tipo = 'BC' then 'S' else 'N' end es_bien_comun,
       case when p.tiene_bien_comun = 1 then 'S' else 'N' end tiene_bien_comun,
       case when p.tipo = 'RP' then 'S' else 'N' end es_padre,
       coalesce(p.eac_base, ' ') eac_base,
       coalesce(substr(p.rol_padre, 1, 5), '0') comuna_padre,
       coalesce(substr(p.rol_padre, 6, 5), '0') manzana_padre,
       coalesce(substr(p.rol_padre, 11, 5), '0') predio_padre,
       coalesce(pe.num_partes, 0) num_partes,
       -- TODO: registrar unidades bc1 y bc2, si tiene comun
       0 as unidades_bc1,
       0 as unidades_bc2,
       coalesce(p.anulacion_sobretasa, ' ') anulacion_sobretasa,
       coalesce(a.avaluo_global, 0) avaluo_global,
       coalesce(p.avaluo_global, 0) avaluo_global_vig,
       coalesce(lts.cod_ah, ' ') ah,
       coalesce(p.tipo_abandono, ' ') tipo_abandono,
       coalesce(p.inicio_sobretasa, 0) inicio_sobretasa,
       coalesce(p.fin_periodo, 0) fin_sobretasa,
       round(coalesce(pe1.factor_exencion * 100, 0), 2) factor_exencion1,
       round(coalesce(pe2.factor_exencion * 100, 0), 2) factor_exencion2,
       coalesce(pm.piso_maximo, '') piso,
       '---' marca_municipal
  from av30_proceso.proceso s
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro
  join av30_simulacion.predio ps
        on ps.id_proceso = s.id_avaluo
       and ps.rol = p.rol
  left join av30_simulacion.predio_avaluo a
        on a.id_proceso = s.id_avaluo
       and a.rol = p.rol
  left join av30_catastro_ext.predio pe
        on pe.id_catastro = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro_ext.predio_terreno pt
        on pt.id_catastro = s.id_catastro
       and pt.rol = p.rol
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = s.id_catastro 
       and pm.rol = p.rol
  left join av30_simulacion.linea lts
        on lts.id_proceso = s.id_avaluo 
       and lts.rol = pt.rol_superficie_maxima 
       and lts.tipo_terreno = 1
       and lts.num_linea = pt.num_linea_superficie_maxima 
  left join av30_catastro.predio_exencion pe1
        on pe1.id_catastro = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_catastro = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  left join av30_simulacion.predio_avaluo_exento e
        on e.id_proceso = s.id_avaluo
       and e.rol = p.rol
  -- left join av30_param_construccion.comuna_grupo_comunas cgc
  left join av30_param_construccion.factor_construccion_grupo_comunas cgc
        -- on cgc.id_proceso = s.id_avaluo
        on cgc.id_param = s.id_param_factor_construccion
       and cgc.cod_comuna = p.cod_comuna
  left join av30_simulacion.predio_factor frc
        on frc.id_proceso = s.id_avaluo
       and frc.rol = p.rol
       and frc.cod_factor = 'RECAM'
 where s.eac = {eac}
   and s.simulacion = {simulacion}
 order by
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp
       ) t
  into outfile '{directorio}/{archivo}' 
fields terminated by '|' 
 lines terminated by '\n'
'''
