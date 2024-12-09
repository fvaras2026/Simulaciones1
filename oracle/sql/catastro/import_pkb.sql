create or replace package body avl_catastro.import_catastro_pkg as

procedure import_catastro is
begin
    import_predios();
    import_bienes_comunes();
    import_lineas();
    import_giro();

    registra_info_pkg.registra_superficie_construccion();
    registra_info_pkg.registra_superficie_hijos();
    registra_info_pkg.registra_superficie_terreno();
end import_catastro;

procedure import_predios is
    l_hoy date;
begin
    l_hoy := sysdate;

    -- predios
    insert into avl_catastro.predio(
           rol_cnp,
           fecha_insert,
           cod_comuna_actual,
           manzana_actual,
           predio_actual,
           rol_cnp_padre,
           tipo,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           fecha_inicio_vigencia,
           fecha_fin_vigencia,
           piso_maximo,
           otro,
           /* TODO: revisar!!!
           tipo_abandono,
           anulacion_sobretasa,
           */
           anulacion_sobretasa,
           tipo_abandono,
           inicio_periodo_sobretasa,
           fin_periodo_sobretasa) 
    select distinct
           p.rol,    -- TODO: dato CNP, pasar por conversion
           l_hoy,    -- TODO: si se trae desde DW, deberia venir con fecha de creacion
           p.comuna, -- TODO: dato actual!
           p.manzana,
           p.predio,
           p.rol_padre,
           case when p.peac_ind_copropiedad = 'B' then 'BC' -- revisar!
                when p.peac_ind_padre_hijo  = 'P' then 'PA' -- revisar!
                when p.peac_ind_padre_hijo  = 'H' and p.rol_padre is not null then 'HI' -- revisar!
                else 'IN' 
           end,
           p.peac_tica_codigo,
           p.peac_distancia_a_camino,
           case when p.peac_ind_copropiedad = 'C' then 1
                else null 
           end,
           p.peac_dest_codigo,
           p.peac_ubicacion,
           p.peac_superficie_lin_tierra,
           p.peac_superficie_lin_tierra,
           case when p.peac_peri_agno_vig_desde is null 
                then null
                else to_date(p.peac_peri_agno_vig_desde 
                             || '-0' 
                             || case when p.peac_peri_semestre_vig_desde = 1 then '1' else '7' end 
                             || '-01',
                             'YYYY-MM-DD')
           end as fecha_inicio_vigencia,
           case when p.peac_peri_agno_vig_hasta is null 
                then null
                else to_date(p.peac_peri_agno_vig_hasta 
                             || '-0' 
                             || case when p.peac_peri_semestre_vig_hasta = 1 then '1' else '7' end 
                             || '-01',
                             'YYYY-MM-DD')                         
           end as fecha_fin_vigencia,
           p.peac_piso_maximo,
           p.peac_ind_otro_1,
           p.peac_tian_codigo,
           p.peac_causal_apli_stasa,
           p.peac_cas_ini_ano * 10 + p.peac_cas_ini_sem,
           p.peac_cas_ter_ano * 10 + p.peac_cas_ter_sem
      from admin.bbrr_predio_eac p
      left join admin.bbrr_predio_eac p0
            on p0.rol = p.rol
           and p0.peac_eacs_codigo > p.peac_eacs_codigo
      left join avl_catastro.predio p00
            on p00.rol_cnp = p.rol
     where p0.rol is null
       and p00.rol_cnp is null;

    -- EAC predios
    insert into avl_catastro.predio_eac(
           rol_cnp,
           eac,
           eac_base,
           fecha_inicio,
           fecha_insert)
    select distinct
           p.rol,    -- TODO: dato CNP, pasar por conversion
           to_number(p.peac_eacs_codigo),
           to_number(p.peac_eacs_codigo), -- TODO: revisar
           case when p.peac_peri_agno_vig_desde is null 
                then null
                else to_date(p.peac_peri_agno_vig_desde 
                             || '-0' 
                             || case when p.peac_peri_semestre_vig_desde = 1 then '1' else '7' end 
                             || '-01',
                             'YYYY-MM-DD')
           end as fecha_inicio,
           l_hoy     -- TODO: si se trae desde DW, deberia venir con fecha de creacion
      from admin.bbrr_predio_eac p
      left join admin.bbrr_predio_eac p0
            on p0.rol = p.rol
           and p0.peac_eacs_codigo > p.peac_eacs_codigo
      left join avl_catastro.predio_eac p00
            on p00.rol_cnp = p.rol
     where p0.rol is null
       and p00.rol_cnp is null;

    -- avaluo predios
    insert into avl_catastro.avaluo_predio(
           rol_cnp,
           fecha_insert,
           eac,
           eac_base,
           cod_comuna_actual,
           manzana_actual,
           predio_actual,
           rol_cnp_padre,
           tipo,
           tipo_camino,
           distancia_a_camino,
           tiene_bien_comun,
           cod_destino,
           cod_ubicacion,
           superficie,
           superficie_terreno,
           fecha_inicio_vigencia,
           fecha_fin_vigencia,
           piso_maximo,
           otro,
           avaluo_terreno,
           avaluo_construccion,
           avaluo_global,
           avaluo_agroindustrial,
           avaluo_casa_patronal,
           avaluo_obras_complementarias,
           avaluo_total,
           avaluo_exento,
           moneda_avaluo_exento,
           tipo_abandono,
           anulacion_sobretasa,
           inicio_periodo_sobretasa,
           fin_periodo_sobretasa) 
    select distinct
           p.rol,    -- TODO: dato CNP, pasar por conversion
           l_hoy,    -- TODO: si se trae desde DW, deberia venir con fecha de creacion
           to_number(p.peac_eacs_codigo),
           to_number(p.peac_eacs_codigo), -- TODO: revisar
           p.comuna, -- TODO: dato actual!
           p.manzana,
           p.predio,
           p.rol_padre,
           case when p.peac_ind_copropiedad = 'B' then 'BC' -- revisar!
                when p.peac_ind_padre_hijo  = 'P' then 'PA' -- revisar!
                when p.peac_ind_padre_hijo  = 'H' and p.rol_padre is not null then 'HI' -- revisar!
                else 'IN' 
           end,
           p.peac_tica_codigo,
           p.peac_distancia_a_camino,
           case when p.peac_ind_copropiedad = 'C' then 1
                else null 
           end,
           p.peac_dest_codigo,
           p.peac_ubicacion,
           p.peac_superficie_lin_tierra,
           p.peac_superficie_lin_tierra,
           case when p.peac_peri_agno_vig_desde is null 
                then null
                else to_date(p.peac_peri_agno_vig_desde 
                             || '-0' 
                             || case when p.peac_peri_semestre_vig_desde = 1 then '1' else '7' end 
                             || '-01',
                             'YYYY-MM-DD')
           end as fecha_inicio_vigencia,
           case when p.peac_peri_agno_vig_hasta is null 
                then null
                else to_date(p.peac_peri_agno_vig_hasta 
                             || '-0' 
                             || case when p.peac_peri_semestre_vig_hasta = 1 then '1' else '7' end 
                             || '-01',
                             'YYYY-MM-DD')                         
           end as fecha_fin_vigencia,
           p.peac_piso_maximo,
           p.peac_ind_otro_1,
           coalesce(p.peac_avaluo_lin_tierra, 0),
           coalesce(p.peac_avaluo_lin_constr, 0),
           coalesce(p.peac_avaluo_global, 0),
           coalesce(p.peac_avaluo_agroindustrial, 0),
           coalesce(p.peac_avaluo_casa_patronal, 0),
           coalesce(p.peac_avaluo_oocc, 0),
           coalesce(p.peac_avaluo_total, 0),
           coalesce(p.peac_avaluo_exento, 0),
           p.peac_agno_calculo_exencion * 10 + p.peac_sem_calculo_exencion,
           p.peac_tian_codigo,
           p.peac_causal_apli_stasa,
           p.peac_cas_ini_ano * 10 + p.peac_cas_ini_sem,
           p.peac_cas_ter_ano * 10 + p.peac_cas_ter_sem
      from admin.bbrr_predio_eac p
      left join admin.bbrr_predio_eac p0
            on p0.rol = p.rol
           and p0.peac_eacs_codigo > p.peac_eacs_codigo
      left join avl_catastro.avaluo_predio a0
            on a0.rol_cnp = p.rol
           and a0.fecha_inicio_vigencia =  
                     to_date(p.peac_peri_agno_vig_desde 
                             || '-0' 
                             || case when p.peac_peri_semestre_vig_desde = 1 then '1' else '7' end 
                             || '-01',
                             'YYYY-MM-DD')
     where p0.rol is null
       and a0.rol_cnp is null;

    commit;

    -- exencion 1
    insert into avl_catastro.exencion_predio(
           rol_cnp,
           cod_exencion,
           ano_exencion,
           fecha_insert
    )
    select p.rol,
           lpad(p.peac_tiex_codigo1, 3, '0'),
           p.peac_agno_term_exencion1,
           sysdate   -- TODO: si se trae desde DW, deberia venir con fecha de creacion
      from admin.bbrr_predio_eac p
      left join avl_catastro.exencion_predio e0 
            on e0.rol_cnp = p.rol 
           and e0.cod_exencion = lpad(p.peac_tiex_codigo1, 3, '0')
           and e0.ano_exencion = p.peac_agno_term_exencion1
     where p.peac_tiex_codigo1 is not null
       and e0.rol_cnp is null;

    commit;

    -- exencion 2
    insert into avl_catastro.exencion_predio(
           rol_cnp,
           cod_exencion,
           ano_exencion,
           fecha_insert
    )
    select p.rol,
           lpad(p.peac_tiex_codigo2, 3, '0'),
           p.peac_agno_term_exencion2,
           sysdate   -- TODO: si se trae desde DW, deberia venir con fecha de creacion
      from admin.bbrr_predio_eac p
      left join avl_catastro.exencion_predio e0
            on e0.rol_cnp = p.rol
           and e0.cod_exencion = lpad(p.peac_tiex_codigo2, 3, '0')
           and e0.ano_exencion = p.peac_agno_term_exencion2
     where p.peac_tiex_codigo2 is not null
       and e0.rol_cnp is null;
    
    commit;

end import_predios;

procedure import_lineas is
begin
    -- lineas
    insert into avl_catastro.linea(
           rol_cnp,
           tipo_linea,
           linea,
           fecha_insert,
           superficie,
           cantidad_pisos,
           cod_destino,
           ano_construccion,
           clase_construccion,
           calidad_construccion,
           cod_condicion_especial,
           sector,
           clase_suelo,
           area_homogenea,
           frente,
           fondo_ext,
           cod_coef_caso_excepcional,
           cod_exencion,
           coef_corrector_comercial,
           coef_depreciacion,
           coef_guia_comercial,
           coef_otros,
           coef_altura,
           coef_corrector_terreno,
           coef_caso_excepcional,
           coef_frente_fondo,
           coef_guia_terreno,
           coef_superficie
           -- cod_condicion,
           )
    select l.rol,    -- TODO: dato CNP, pasar por conversion
           l.lp_tipo_linea,
           l.lp_numero,
           sysdate,  -- TODO: si se trae desde DW, deberia venir con fecha de creacion
           coalesce(case when l.lp_tipo_linea = 'C' then l.lp_superficie_volumen else l.lp_superficie end, 0),
           l.lp_numero_pisos,
           l.lp_dest_codigo,
           l.lp_agno_construccion,
           l.lp_clco_codigo,
           l.lp_caco_codigo,
           l.lp_coes_codigo,
           l.lp_seco_codigo,
           l.lp_clss_codigo,
           l.lp_zdcs_codigo,
           l.lp_frente,
           l.lp_fondo,
           l.lp_aj_cexcep_cod,
           l.lp_tiex_codigo,
           l.lp_coef_corrector_com,
           l.lp_coef_edad_construccion,
           l.lp_coef_guia_com,
           case when l.lp_tipo_linea = 'C' and l.lp_otro_coef = 0 then 1 else l.lp_otro_coef end,
           l.lp_aj_altura,
           l.lp_coef_corrector_terr,
           case when l.lp_aj_cexcep_fac = 0 then null else l.lp_aj_cexcep_fac end,
           l.lp_aj_frefondo,
           l.lp_coef_guia,
           l.lp_aj_superf
           -- l.lp_coes_codigo,
      from admin.bbrr_maestro_lineas l
      join avl_catastro.predio p
            on p.rol_cnp = l.rol
      left join admin.bbrr_maestro_lineas l0
            on l0.rol = l.rol
           and l0.lp_tipo_linea = l.lp_tipo_linea
           and l0.lp_numero = l.lp_numero
           and l0.peac_eacs_codigo > l.peac_eacs_codigo
      left join avl_catastro.linea l00     
            on l00.rol_cnp = l.rol
           and l00.tipo_linea = l.lp_tipo_linea
           and l00.linea = l.lp_numero
     where l0.rol is null
       and l00.rol_cnp is null;

    -- avaluo lineas
    insert into avl_catastro.avaluo_linea(
           rol_cnp,
           tipo_linea,
           linea,
           fecha_inicio_vigencia,
           superficie,
           cantidad_pisos,
           cod_destino,
           ano_construccion,
           clase_construccion,
           calidad_construccion,
           cod_condicion_especial,
           sector,
           clase_suelo,
           area_homogenea,
           frente,
           fondo_ext,
           cod_coef_caso_excepcional,
           cod_exencion,
           coef_corrector_comercial,
           coef_depreciacion,
           coef_guia_comercial,
           coef_otros,
           coef_altura,
           coef_corrector_terreno,
           coef_caso_excepcional,
           coef_frente_fondo,
           coef_guia_terreno,
           coef_superficie,
           -- cod_condicion,
           avaluo)
    select l.rol,    -- TODO: dato CNP, pasar por conversion
           l.lp_tipo_linea,
           l.lp_numero,
           p.fecha_inicio_vigencia,
           coalesce(case when l.lp_tipo_linea = 'C' then l.lp_superficie_volumen else l.lp_superficie end, 0),
           l.lp_numero_pisos,
           l.lp_dest_codigo,
           l.lp_agno_construccion,
           l.lp_clco_codigo,
           l.lp_caco_codigo,
           l.lp_coes_codigo,
           l.lp_seco_codigo,
           l.lp_clss_codigo,
           l.lp_zdcs_codigo,
           l.lp_frente,
           l.lp_fondo,
           l.lp_aj_cexcep_cod,
           l.lp_tiex_codigo,
           l.lp_coef_corrector_com,
           l.lp_coef_edad_construccion,
           l.lp_coef_guia_com,
           case when l.lp_tipo_linea = 'C' and l.lp_otro_coef = 0 then 1 else l.lp_otro_coef end,
           l.lp_aj_altura,
           l.lp_coef_corrector_terr,
           case when l.lp_aj_cexcep_fac = 0 then null else l.lp_aj_cexcep_fac end,
           l.lp_aj_frefondo,
           l.lp_coef_guia,
           l.lp_aj_superf,
           -- l.lp_coes_codigo,
           l.lp_avaluo_total
      from admin.bbrr_maestro_lineas l
      join avl_catastro.predio p
            on p.rol_cnp = l.rol
      left join admin.bbrr_maestro_lineas l0
            on l0.rol = l.rol
           and l0.lp_tipo_linea = l.lp_tipo_linea
           and l0.lp_numero = l.lp_numero
           and l0.peac_eacs_codigo > l.peac_eacs_codigo
      left join avl_catastro.avaluo_linea a0 
            on a0.rol_cnp = l.rol
           and a0.tipo_linea = l.lp_tipo_linea
           and a0.linea = l.lp_numero
           and a0.fecha_inicio_vigencia = p.fecha_inicio_vigencia
     where l0.rol is null
       and a0.rol_cnp is null;
end import_lineas;

procedure import_bienes_comunes is
begin
    insert into avl_catastro.bien_comun(
           rol_cnp_predio,
           rol_cnp_bien_comun,
           fecha_insert,
           fecha_inicio_vigencia,
           fecha_inicio_estado,
           coef_prorrateo
           )
    select p.rol_cnp,
           bc.rol_bc,
           sysdate,  -- TODO: si se trae desde DW, deberia venir con fecha de creacion
           p.fecha_inicio,
           p.fecha_inicio,
           bc.pb_coef_prorrateo
      from avl_catastro.predio_eac p
      join admin.bbrr_bienes_comunes bc
            on bc.rol = p.rol_cnp
           and bc.peac_eacs_codigo = p.eac_base
      left join admin.bbrr_bienes_comunes bc0
            on bc0.rol = bc.rol
           and bc0.rol_bc = bc.rol_bc 
           and (bc0.peac_eacs_codigo > bc.peac_eacs_codigo or 
                (bc0.peac_eacs_codigo = bc.peac_eacs_codigo and 
                 bc0.pb_fecha_carga_dw > bc.pb_fecha_carga_dw))
               -- OJO: duplicated!  
               -- ojo, fecha_carga_dw debe llevarse a date, por ahora no importa
      left join avl_catastro.bien_comun bc00
            on bc00.rol_cnp_predio = p.rol_cnp
           and bc00.rol_cnp_bien_comun = bc.rol_bc
     where bc0.rol is null
       and bc00.rol_cnp_predio is null;
end import_bienes_comunes;

procedure import_giro is
begin
    insert into avl_catastro.cuota_semestral (
           rol_cnp,
           numero_cuota,
           fecha_inicio_vigencia,
           fecha_insert,
           monto_neto,
           monto_adicional,
           monto_sobretasa,
           monto_total)
    select g.rol,
           1, -- al parecer viene solo la cuota 1 en archivo de giro
           to_date(p.peac_peri_agno_vig_desde 
                   || '-0' 
                   || case when p.peac_peri_semestre_vig_desde = 1 then '1' else '7' end 
                   || '-01',
                   'YYYY-MM-DD'),
           sysdate,  -- TODO: si se trae desde DW, deberia venir con fecha de creacion
           g.neta_sem,
           g.adicional_sem,
           g.sobretasa_sem,
           coalesce(g.neta_sem, 0) + coalesce(g.sobretasa_sem, 0) + coalesce(g.adicional_sem, 0)
      from admin.bbrr_giro_semestral g
      join admin.bbrr_predio_eac p
            on p.rol = g.rol
      join avl_catastro.predio p0 
            on p0.rol_cnp = g.rol
      left join avl_catastro.cuota_semestral c0
            on c0.rol_cnp = g.rol
           and c0.numero_cuota = 1
           and c0.fecha_inicio_vigencia = to_date(p.peac_peri_agno_vig_desde 
                                                  || '-0' 
                                                  || case when p.peac_peri_semestre_vig_desde = 1 then '1' else '7' end 
                                                  || '-01',
                                                  'YYYY-MM-DD')
     where c0.rol_cnp is null;
end import_giro;

end import_catastro_pkg;
/
