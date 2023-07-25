truncate table av30_stage.predio;

/*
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
       coalesce(p.avaluo_exento, 0) avaluo_exento,
       -- TODO: registrat tipo avaluo exento catastro, si es que tiene sentido
       0 as tipo_avaluo_exento,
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
       coalesce(pe.cod_ah, ' ') ah,
       coalesce(p.tipo_abandono, ' ') tipo_abandono,
       coalesce(p.inicio_sobretasa, 0) inicio_sobretasa,
       coalesce(p.fin_periodo, 0) fin_sobretasa,
       round(coalesce(pe1.factor_exencion * 100, 0), 2) factor_exencion1,
       round(coalesce(pe2.factor_exencion * 100, 0), 2) factor_exencion2,
       coalesce(p.piso_maximo, 0) piso,
       '---' marca_municipal
       
  from avaluo30.v_ultima_simulacion s
  join av30_catastro.predio p
        on p.id_proceso = s.id_catastro
  left join av30_catastro_ext.predio pe
        on pe.id_proceso = s.id_catastro
       and pe.rol = p.rol
  left join av30_catastro.predio_exencion pe1
        on pe1.id_proceso = s.id_catastro
       and pe1.rol = p.rol
       and pe1.numero = 1
  left join av30_catastro.predio_exencion pe2
        on pe2.id_proceso = s.id_catastro
       and pe2.rol = p.rol
       and pe2.numero = 2
  left join av30_param_construccion.comuna_grupo_comunas cgc
        on cgc.id_proceso = s.id
       and cgc.cod_comuna = p.cod_comuna
 order by
       p.cod_comuna_cnp,
       p.manzana_cnp,
       p.num_predio_cnp
       ) t

 -- where sco.id = 334

  into outfile 'export/sim/maepreeac.csv' 
fields terminated by '|' 
 lines terminated by '\n';
*/

load data infile 'E:/Reavaluo_SNE_2023/maepreeac.csv'
into table av30_stage.predio
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    pnb_comuna_cnp,
    pnb_manzana_cnp,
    pnb_predio_cnp,
    peac_eacs_codigo,
    peac_dest_codigo,
    peac_peri_agno_vig_desde,
    @peac_peri_agno_vig_hasta,
    peac_ubicacion,
    @peac_avaluo_total,
    @peac_avaluo_exento,
    @tipo_exencion,
    @peac_avaluo_lin_tierra,
    @peac_avaluo_lin_constr,
    peac_tiex_codigo1,
    peac_tiex_codigo2,
    @peac_agno_term_exencion1,
    @peac_agno_term_exencion2,
    peac_grco_codigo,
    peac_ind_otro_1,
    -- pendiente, no hay bienes comunes en agricola
    @es_bien_comun,
    @tiene_bien_comun,
    -- revisar (no hay padre-hijo en este avaluo agricola)
    @peac_ind_padre_hijo,
    -- pendiente (no hay padre-hijo en este avaluo agricola)
    @eac_padre,
    pren_comuna_cnp_padre,
    pren_manzana_cnp_padre,
    pren_predio_cnp_padre,
    -- revisar (no hay padre-hijo en este avaluo agricola)
    @num_hijos,
    -- pendiente, no hay bienes comunes en agricola
    @unidades_bien_comun_1,
    @unidades_bien_comun_2,
    -- pendiente, no hay sobretasa en agricola
    @tipo_anulacion_sobretasa
    @peac_avaluo_global,
    @avaluo_global_anterior,
    @area_homogenea,
    @ind_abandono,
    -- pendiente, no hay sobretasa en agricola
    @periodo_inicio_sobretasa,
    @periodo_fin_sobretasa,
    -- estos datos salen de tabla de exenciones, no se cargan en predios
    @porcentaje_exencion_1,
    @porcentaje_exencion_2,
    @peac_piso_maximo,
    @peac_marca_munic_1,
    /*
    @peac_ind_exencion_total,
    peac_ind_fallo,
    peac_ind_siniestro,
    peac_ind_otro_2,
    peac_ind_otro_3,
    @peac_avaluo_agroindustrial,
    @peac_avaluo_casa_patronal,
    @peac_avaluo_oocc,
    @peac_avaluo_redondeo,
    peac_peri_semestre_vig_desde,
    peac_peri_semestre_vig_hasta,
    peac_dile_codigo_dispo1,
    peac_dile_codigo_dispo2,
    peac_dile_codigo_dispo3,
    peac_dile_codigo_dispo4,
    peac_dile_codigo_dispo5,
    peac_dile_codigo_dispo6,
    peac_superficie_lin_tierra,
    peac_dole_regional,
    peac_dole_numero,
    peac_dole_agno,
    peac_dole_fecha_emision,
    peac_contr_ultima_resol,
    peac_mov_tipo_movimiento,
    peac_mov_unidad,
    peac_mov_agno,
    peac_mov_folio,
    peac_mov_fecha_fiscalizacion,
    peac_mov_fecha_formulario,
    cont_rut_fiscalizador,
    cont_dv_fiscalizador,
    peac_mov_rut_fiscalizador,
    peac_mov_dv_fiscalizador,
    peac_mov_clave_peticion,
    peac_mov_folio_peticion,
    peac_mov_fecha_peticion,
    peac_mov_codigo_peticion,
    peac_mto_exencion_casa_patronal,
    @peac_agno_termino_oomm,
    @peac_distancia_a_camino,
    @peac_porc_ajuste,
    peac_mosaico,
    peac_tica_codigo,
    peac_ind_otro_4,
    peac_tian_codigo,
    peac_ind_renovacion_urbana,
    @peac_rnur_numero,
    peac_ultima_linea_tierra,
    peac_ultima_linea_cons,
    peac_tipo_exencion,
    @peac_agno_calculo_exencion,
    peac_sem_calculo_exencion,
    peac_tiop_codigo,
    @peac_tiex_porc_exen1,
    @peac_tiex_porc_exen2,
    @peac_ortofoto,
    peac_huso,
    @peac_utm_este,
    @peac_utm_norte,
    peac_bc_tipo_coprop,
    @peac_cas_anu_ano,
    @peac_cas_anu_sem,
    peac_causal_apli_stasa,
    @peac_cas_ini_ano,
    @peac_cas_ini_sem,
    @peac_cas_ter_ano,
    @peac_cas_ter_sem,
    @peac_cas_decrmu_num,
    @peac_cas_decrmu_ano,
    @peac_marca_munic_2,
    @peac_marca_munic_3,
    @peac_marca_munic_4,
    peac_subdestino,
    @peri_agno_mes,
    @peac_fecha_carga_dw
    */
)
set -- peac_agno_calculo_exencion = nullif(@peac_agno_calculo_exencion, ''),
    peac_agno_term_exencion1 = nullif(@peac_agno_term_exencion1, ''),
    peac_agno_term_exencion2 = nullif(@peac_agno_term_exencion2, ''),
    -- peac_agno_termino_oomm = nullif(@peac_agno_termino_oomm, ''),
    -- peac_avaluo_agroindustrial = nullif(@peac_avaluo_agroindustrial, ''),
    -- peac_avaluo_casa_patronal = nullif(@peac_avaluo_casa_patronal, ''),
    peac_avaluo_exento = nullif(@peac_avaluo_exento, ''),
    peac_avaluo_global = nullif(@peac_avaluo_global, ''),
    peac_avaluo_lin_constr = nullif(@peac_avaluo_lin_constr, ''),
    peac_avaluo_lin_tierra = nullif(@peac_avaluo_lin_tierra, ''),
    -- peac_avaluo_oocc = nullif(@peac_avaluo_oocc, ''),
    -- peac_avaluo_redondeo = nullif(@peac_avaluo_redondeo, ''),
    peac_avaluo_total = nullif(@peac_avaluo_total, ''),
    -- peac_cas_anu_ano = nullif(@peac_cas_anu_ano, ''),
    -- peac_cas_anu_sem = nullif(@peac_cas_anu_sem, ''),
    -- peac_cas_decrmu_ano = nullif(@peac_cas_decrmu_ano, ''),
    -- peac_cas_decrmu_num = nullif(@peac_cas_decrmu_num, ''),
    -- peac_cas_ini_ano = nullif(@peac_cas_ini_ano, ''),
    -- peac_cas_ini_sem = nullif(@peac_cas_ini_sem, ''),
    -- peac_cas_ter_ano = nullif(@peac_cas_ter_ano, ''),
    -- peac_cas_ter_sem = nullif(@peac_cas_ter_sem, ''),
    peac_distancia_a_camino = nullif(@peac_distancia_a_camino, ''),
    peac_ind_exencion_total = nullif(@peac_ind_exencion_total, ''), 
    peac_marca_munic_1 = nullif(@peac_marca_munic_1, ''),
    peac_marca_munic_2 = nullif(@peac_marca_munic_2, ''),
    peac_marca_munic_3 = nullif(@peac_marca_munic_3, ''),
    peac_marca_munic_4 = nullif(@peac_marca_munic_4, ''),
    peac_ortofoto = nullif(@peac_ortofoto, ''),
    peac_peri_agno_vig_hasta = nullif(@peac_peri_agno_vig_hasta, ''),
    peac_piso_maximo = nullif(@peac_piso_maximo, ''),
    peac_porc_ajuste = nullif(@peac_porc_ajuste, ''),
    peac_rnur_numero = nullif(@peac_rnur_numero, ''),
    peac_tiex_porc_exen1 = nullif(@peac_tiex_porc_exen1, ''),
    peac_tiex_porc_exen2 = nullif(@peac_tiex_porc_exen2, ''),
    peac_utm_este = nullif(@peac_utm_este, ''),
    peac_utm_norte = nullif(@peac_utm_norte, ''),
    peri_agno_mes = nullif(@peri_agno_mes, ''),
    peac_fecha_carga_dw = @peac_fecha_carga_dw,
    fecha_registro = str_to_date(@peac_fecha_carga_dw,'%d%b%Y:%T.%f')
;
