use av30_stage;
/*
-- drop tables
drop table if exists av30_stage.bien_comun cascade;
drop table if exists av30_stage.giro cascade;
drop table if exists av30_stage.linea cascade;
drop table if exists av30_stage.linea_sim cascade;
drop table if exists av30_stage.predio cascade;
drop table if exists av30_stage.predio_ext cascade;
drop table if exists av30_stage.predio_sim cascade;
drop table if exists av30_stage.valor_suelo cascade;
*/
-- create tables

create table av30_stage.bien_comun (
    eac varchar(10),
    cmn_cnp varchar(5),
    comuna varchar(5) as (lpad(cmn_cnp, 5, '0')),
    mnz_cnp varchar(5),
    manzana varchar(5) as (lpad(mnz_cnp, 5, '0')),
    prd_cnp varchar(5),
    predio varchar(5) as (lpad(prd_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    cmn_bc_cnp varchar(5),
    comuna_bc varchar(5) as (lpad(cmn_bc_cnp, 5, '0')),
    mnz_bc_cnp varchar(5),
    manzana_bc varchar(5) as (lpad(mnz_bc_cnp, 5, '0')),
    prd_bc_cnp varchar(5),
    predio_bc varchar(5) as (lpad(prd_bc_cnp, 5, '0')),
    rol_bc varchar(15) as (concat(comuna_bc, manzana_bc, predio_bc)),
    factor_prorrateo decimal(8,6),
    pos varchar(1),
    fecha_carga_dw datetime,
    periodo mediumint
);

alter table av30_stage.bien_comun add index idx_stgbcm_rol(rol, eac);
alter table av30_stage.bien_comun add index idx_stgbcm_rbc(rol, rol_bc);

create table av30_stage.giro (
    comuna_actual varchar(5),
    manzana_actual varchar(5),
    predio_actual varchar(5),
    neta_sem decimal(20,0),
    adicional_sem decimal(20,0),
    sobretasa_sem decimal(20,0),
    sobret_0275_sem decimal(20,0),
    aseo_sem decimal(20,0),
    comuna varchar(5) as (lpad(comuna_actual, 5, '0')),
    manzana varchar(5) as (lpad(manzana_actual, 5, '0')),
    predio varchar(5) as (lpad(predio_actual, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio))
);

alter table av30_stage.giro add index idx_stggir_cmn(comuna);
alter table av30_stage.giro add index idx_stggir_rol(rol);

create table av30_stage.linea (
    peac_eacs_codigo varchar(5),            -- EAC
    pnb_comuna_cnp varchar(5),
    pnb_manzana_cnp varchar(5),
    pnb_predio_cnp varchar(5),
    lp_tipo_linea varchar(1),
    lp_numero decimal(4,0),
    lp_avaluo_total decimal(20,0),
    lp_agno_construccion decimal(4,0),
    lp_superficie_volumen decimal(10,2),    -- superficie o volumen de la linea
    lp_numero_pisos decimal(4,0),           -- numero de pisos de linea de construccion
    lp_coef_guia_com decimal(6,2),
    lp_coef_corrector_com decimal(6,2),
    lp_otro_coef decimal(6,2),              -- otro coeficiente
    lp_superficie decimal(15,2),            -- superficie de linea de tierra segun tipo (Ha o m2)
    lp_coef_guia decimal(6,2),              -- coeficiente guia terreno no agricola
    lp_frente decimal(8,2),
    lp_fondo decimal(9,0),
    lp_coef_uso_exclusivo decimal(5,2),
    lp_coef_corrector_terr decimal(5,2),
    lp_coes_codigo varchar(5),              -- codigo condicion especial
    lp_tiex_codigo varchar(5),              -- identificador exencion
    lp_zdcs_codigo varchar(6),              -- area homogenea para EAC 7, zona caracteristicas similares para EAC 04
    lp_dest_codigo varchar(5),              -- destino
    lp_caco decimal(3,0),                   -- calidad de construccion
    lp_clco_codigo varchar(5),              -- clase de construccion
    lp_esco_codigo varchar(5),              -- estado conservacion
    lp_seco_codigo varchar(3),              -- sector comuna
    lp_clss_codigo varchar(5),              -- subclase de suelo
    lp_coef_edad_construccion decimal(6,3),
    lp_aj_superf decimal(5,2),              -- ajuste superficie (terreno)
    lp_aj_frefondo decimal(5,2),            -- ajuste frente fondo (terreno)
    lp_aj_altura decimal(5,2),
    lp_aj_cexcep_fac decimal(5,2),          -- ajuste caso excepcional (terreno)
    lp_aj_cexcep_cod varchar(5),            -- codigo ajuste caso excepcional (terreno)
    lp_fecha_carga_dw varchar(30),
    peri_agno_mes decimal(6,0),
    fecha_registro datetime,
    comuna varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')),
    predio varchar(5) as (lpad(pnb_predio_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp, lp_tipo_linea, lp_numero)
);

alter table av30_stage.linea add index idx_stglin_cmn(comuna);
alter table av30_stage.linea add index idx_stglin_rol(rol);

create table av30_stage.predio (
    peac_eacs_codigo varchar(5),
    pnb_comuna_cnp varchar(5),
    pnb_manzana_cnp varchar(5),
    pnb_predio_cnp varchar(5),
    peac_grco_codigo varchar(5),
    peac_ubicacion varchar(5),
    peac_dest_codigo varchar(5),
    peac_ind_exencion_total varchar(1),
    peac_ind_fallo varchar(1),
    peac_ind_siniestro varchar(1),
    peac_ind_otro_1 varchar(5),
    peac_ind_otro_2 varchar(5),
    peac_ind_otro_3 varchar(5),
    peac_avaluo_lin_constr decimal(20,0),
    peac_avaluo_lin_tierra decimal(20,0),
    peac_avaluo_total decimal(20,0),
    peac_avaluo_agroindustrial decimal(20,0),
    peac_avaluo_casa_patronal decimal(20,0),
    peac_avaluo_exento decimal(20,0),
    peac_avaluo_oocc decimal(20,0),
    peac_avaluo_global decimal(20,0),
    peac_avaluo_redondeo decimal(20,0),
    peac_tiex_codigo1 varchar(5),
    peac_agno_term_exencion1 decimal(4,0),
    peac_tiex_codigo2 varchar(5),
    peac_agno_term_exencion2 decimal(4,0),
    peac_peri_agno_vig_desde decimal(4,0),
    peac_peri_semestre_vig_desde decimal(1,0),
    peac_peri_agno_vig_hasta decimal(4,0),
    peac_peri_semestre_vig_hasta decimal(1,0),
    peac_dile_codigo_dispo1 varchar(5),
    peac_dile_codigo_dispo2 varchar(5),
    peac_dile_codigo_dispo3 varchar(5),
    peac_dile_codigo_dispo4 varchar(5),
    peac_dile_codigo_dispo5 varchar(5),
    peac_dile_codigo_dispo6 varchar(5),
    peac_superficie_lin_tierra decimal(15,2),
    peac_dole_regional varchar(5),
    peac_dole_numero varchar(10),
    peac_dole_agno decimal(4,0),
    peac_dole_fecha_emision varchar(10),
    peac_contr_ultima_resol varchar(20),
    peac_mov_tipo_movimiento varchar(10),
    peac_mov_unidad varchar(10),
    peac_mov_agno decimal(4,0),
    peac_mov_folio varchar(10),
    peac_mov_fecha_fiscalizacion varchar(10),
    peac_mov_fecha_formulario varchar(10),
    cont_rut_fiscalizador varchar(10),
    cont_dv_fiscalizador varchar(1),
    peac_mov_rut_fiscalizador varchar(10),
    peac_mov_dv_fiscalizador varchar(1),
    peac_mov_clave_peticion varchar(10),
    peac_mov_folio_peticion varchar(10),
    peac_mov_fecha_peticion varchar(10),
    peac_mov_codigo_peticion varchar(10),
    peac_mto_exencion_casa_patronal varchar(10),
    peac_agno_termino_oomm decimal(4,0),
    peac_distancia_a_camino decimal(10,0),
    peac_porc_ajuste decimal(5,2),
    peac_mosaico varchar(10),
    peac_tica_codigo varchar(5),
    peac_ind_otro_4 varchar(5),
    peac_tian_codigo varchar(5),
    pren_comuna_cnp_padre varchar(5),
    pren_manzana_cnp_padre varchar(5),
    pren_predio_cnp_padre varchar(5),
    peac_ind_renovacion_urbana varchar(5),
    peac_ind_padre_hijo varchar(5),
    peac_ind_copropiedad varchar(5),
    peac_rnur_numero decimal(10,0),
    peac_ultima_linea_tierra decimal(4,0),
    peac_ultima_linea_cons varchar(10),
    peac_tipo_exencion varchar(5),
    peac_agno_calculo_exencion decimal(4,0),
    peac_sem_calculo_exencion varchar(1),
    peac_tiop_codigo varchar(5),
    peac_tiex_porc_exen1 decimal(5,2),
    peac_tiex_porc_exen2 decimal(5,2),
    peac_ortofoto varchar(10),
    peac_huso varchar(10),
    peac_utm_este decimal(10,0),
    peac_utm_norte decimal(10,0),
    peac_bc_tipo_coprop varchar(5),
    peac_causal_anu_stasa varchar(5),
    peac_cas_anu_ano decimal(4,0),
    peac_cas_anu_sem decimal(1,0),
    peac_causal_apli_stasa varchar(5),
    peac_cas_ini_ano decimal(4,0),
    peac_cas_ini_sem decimal(1,0),
    peac_cas_ter_ano decimal(4,0),
    peac_cas_ter_sem decimal(1,0),
    peac_cas_decrmu_num varchar(10),
    peac_cas_decrmu_ano decimal(4,0),
    peac_piso_maximo decimal(4,0),
    peac_marca_munic_1 varchar(10),
    peac_marca_munic_2 varchar(10),
    peac_marca_munic_3 varchar(10),
    peac_marca_munic_4 varchar(10),
    peac_subdestino varchar(10),
    peri_agno_mes decimal(6,0),
    peac_fecha_carga_dw varchar(30),
    fecha_registro datetime,
    comuna varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')),
    predio varchar(5) as (lpad(pnb_predio_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    comuna_padre varchar(5) as (
        case when trim(pren_comuna_cnp_padre) = '' then null else lpad(pren_comuna_cnp_padre, 5, '0') end),
    manzana_padre varchar(5) as (
        case when trim(pren_manzana_cnp_padre) = '' then null else lpad(pren_manzana_cnp_padre, 5, '0') end),
    predio_padre varchar(5) as (
        case when trim(pren_predio_cnp_padre) = '' then null else lpad(pren_predio_cnp_padre, 5, '0') end),
    rol_padre varchar(15) as (concat(comuna_padre, manzana_padre, predio_padre)),
    primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)
);

alter table av30_stage.predio add index idx_stgpre_cmn(comuna);
alter table av30_stage.predio add index idx_stgpre_rol(rol);

create table av30_stage.predio_ext (
    pnb_comuna_cnp varchar(5),
    pnb_manzana_cnp varchar(5),
    pnb_predio_cnp varchar(5),
    pnb_ind_existencia varchar(1),
    pnb_agno_vigencia decimal(4,0),
    pnb_sem_vigencia decimal(1,0),
    pnb_fojas_cbr varchar(10),
    pnb_numero_cbr decimal(10,0),
    pnb_agno_cbr decimal(4,0),
    pnb_fecha_cbr varchar(10),
    pnb_comu_codigo_postal varchar(10),
    pnb_cod_postal_postal varchar(10),
    pnb_cod_postal_predial varchar(10),
    pnb_direccion_postal varchar(100),
    pnb_direccion_predial varchar(100),
    pnb_pob_villa_predial varchar(100),
    pnb_cont_rut varchar(10),
    pnb_cont_dv varchar(1),
    pnb_prop_rut varchar(10),
    pnb_prop_dv_rut varchar(1),
    pnb_prop_nombre varchar(100),
    pnb_comuna_cnp_matriz varchar(5),
    pnb_manzana_cnp_matriz varchar(5),
    pnb_predio_cnp_matriz varchar(5),
    pnb_comuna_actual varchar(5),
    pnb_manzana_actual varchar(5),
    pnb_predio_actual varchar(5),
    pnb_ultimo_eac_aplicado varchar(5),
    pnb_pago_contribucion varchar(5),
    pnb_perm_edif_num varchar(10),
    pnb_perm_edif_fecha varchar(10),
    pnb_recep_num varchar(10),
    pnb_recep_fecha varchar(10),
    pnb_decre_term_num varchar(10),
    pnb_decre_term_fecha varchar(10),
    peri_agno_mes decimal(6,0),
    pnb_fecha_carga_dw varchar(30),
    comuna varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')),
    predio varchar(5) as (lpad(pnb_predio_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    primary key(pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)
);

alter table av30_stage.predio_ext add index idx_stgprx_rol(rol);

create table av30_stage.predio_descartado (
    rol varchar(15) not null
);

alter table av30_stage.predio_descartado add index idx_prde(rol);

----

create table av30_stage.predio_sim (
    rol varchar(15),
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    avaluo decimal(20,0),
    avaluo_exento decimal(20,0),
    primary key(rol)
);

create table av30_stage.linea_sim (
    rol varchar(15),
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2),
    cod_exencion varchar(5),
    ano_construccion decimal(4,0),
    cod_clase varchar(5),
    calidad decimal(2,0),
    numero_piso decimal(3,0),
    cod_condicion varchar(5),
    sector varchar(3),
    cod_suelo varchar(5),
    frente decimal(8,2),
    fondo decimal(9,0),
    cod_excepcion varchar(5),
    -- factores terreno
    factor_altura decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    -- factores suelo
    factor_rebaja_camino decimal(5,2),
    -- factores construccion
    factor_comuna decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    avaluo decimal(20,0),
    primary key (rol, tipo, num_linea)
);

create table av30_stage.datos_terreno_predio (
    rol varchar(15) not null,
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    primary key (rol)
);

create table av30_stage.valor_suelo (
    vers varchar(2) not null, 
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor1 decimal(15,4) not null,
    valor2 decimal(15,4),
    valor3 decimal(15,4),
    primary key (vers, cod_comuna, sector, clase)
);

create table av30_stage.predios_a_eliminar (
    rol varchar(15) not null,
    primary key (rol)
);

---- 
-- stage para archivos de informatica: brmaecontot, simlinpre, simpreeac, ...

-- 01101|00001|00004|
-- 000000203997546|000000203997546|000000000000000|000000203997546|
-- 000000267619666|000000267619666|000000000000000|
-- 0000000000000|0000000000000|0000000000000|0000000000000|
-- 0000000000000|0000000015064|1|
-- 0000000000000|0|
-- 0000000000000|0000000000000|0000000000000|0000000000000|0000000000000|0|
-- 0000000000000|0000000000000|0000000000000|0000000000000|0000000000000|0|
-- O|U|0000|98|
-- N|N|N|N|TMB810|
-- N|N|A|11|TMB081|
-- 000000000000|113|2055|000|0000|61102001|5|01101|00001|00004
create table av30_stage.brmaecontot (
    cod_comuna_actual varchar(5),
    manzana_actual varchar(5),
    num_predio_actual varchar(5),
    pre_avl_total decimal(20,0),
    pre_avl_exento decimal(20,0),
    pre_avl_afecto decimal(20,0),
    pre_avl_exento_ajustado decimal(20,0), -- igual a pre_avl_exento, a menos que la exencion venza el anho de la simulacion
    reav_avl_total decimal(20,0),
    reav_avl_exento decimal(20,0),
    reav_avl_afecto decimal(20,0),
    pre_neta decimal(20,0),
    pre_adicional decimal(20,0),
    pre_sobretasa decimal(20,0),
    pre_st_0275 decimal(20,0),
    cuota_comparacion decimal(20,0),
    cuota_base decimal(20,0),
    ind_cuota_base varchar(1),
    pre_total_pago decimal(20,0),   -- cuota anterior, ajustada
    pre_concepto varchar(1),
    reav1_neta decimal(20,0),  
    reav1_adicional decimal(20,0),
    reav1_sobretasa decimal(20,0),
    reav1_sin_alza_gradual decimal(20,0),
    reav1_total decimal(20,0),
    reav1_concepto varchar(1),
    reav2_neta decimal(20,0),
    reav2_adicional decimal(20,0),
    reav2_sobretasa decimal(20,0),
    reav2_sin_alza_gradual decimal(20,0),
    reav2_total decimal(20,0),
    reav2_concepto varchar(1),
    destino varchar(1),  
    ubicacion varchar(1),  
    ano_termino_exencion decimal(4,0),  
    simulacion decimal(4,0),
    es_sne varchar(1),  
    afecto_coef_comercial varchar(1),  
    es_dfl2 varchar(1),  
    vigencia_futura varchar(1),  
    area_homogenea varchar(6),  
    tiene_bien_comun varchar(1),  
    es_padre varchar(1),  
    tipo_carta varchar(2),  
    eac_origen varchar(2),  
    area_homogenea_origen varchar(6),  
    contribucion_con_bam decimal(20,0),  
    cod_exencion1 varchar(5),  
    fin_exencion1 decimal(4,0),  
    cod_exencion2 varchar(5),  
    fin_exencion2 decimal(4,0),  
    rut_propietario varchar(10),  
    rut_propietario_dv varchar(1),
    comuna_cnp varchar(5),
    manzana_cnp varchar(5),
    predio_cnp varchar(5),
    rol varchar(15) as (concat(comuna_cnp, manzana_cnp, predio_cnp))
);

alter table av30_stage.brmaecontot add index mcpk(rol);

create table av30_stage.simlinpre (
    dec_cmn_cnp varchar(5),
    dec_mnz_cnp varchar(5),
    dec_prd_cnp varchar(5),
    rol varchar(15) as (concat(dec_cmn_cnp, dec_mnz_cnp, dec_prd_cnp)),
    dec_cod_eac varchar(2),
    dec_tipo_lin varchar(1),
    dec_nro decimal(4,0),
    dec_avaluo decimal(20,0),
    dec_cod_cls_cons varchar(2),
    dec_cod_cld_cons varchar(1),
    dec_ano_cons decimal(4),
    dec_sup_vol varchar(7),
    dec_nro_piso varchar(3),
    dec_cfc_gui_cmr decimal(6,2),
    dec_cfc_crr_cmr decimal(6,2),
    dec_cfc_otro decimal(6,2),
    dec_cfc_dep decimal(6,3),
    dec_cod_dst varchar(1),
    dec_cod_cnd_esp varchar(2),
    dec_cod_est_cons_agr varchar(1),
    des_sup decimal(11,2),
    des_tipo_lna_trr varchar(1),
    des_cod_sec_cmn_agr varchar(2),
    des_cod_tip_exn varchar(3),
    des_cod_suelo varchar(3),
    det_cfc_gui decimal(5,2),
    det_cfc_crr decimal(5,2),
    det_frn decimal(6,2),
    det_fondo varchar(9),
    det_ind_geo varchar(1),
    det_cfc_uso_exclu decimal(5,2),
    det_cod_ah varchar(6),
    det_aj_sup decimal(4,2),
    det_aj_ff decimal(4,2),
    det_aj_alt decimal(4,2),
    det_aj_fac_excep decimal(4,2),
    det_aj_cod_excep varchar(2)
);

alter table av30_stage.simlinpre add index idx_stgslin_rol(rol);

create table av30_stage.simparbcm (
    eac varchar(10),
    comuna varchar(5),
    manzana varchar(5),
    predio varchar(5),
    eac_bc varchar(10),
    comuna_bc varchar(5),
    manzana_bc varchar(5),
    predio_bc varchar(5),
    cnp varchar(15),
    pos varchar(1),
    factor_prorrateo decimal(8,6)
);

create table av30_stage.simpreeac (
    de_cmn_cnp varchar(5),
    de_mnz_cnp varchar(5),
    de_prd_cnp varchar(5),
    rol varchar(15) as (concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp)),
    de_cod_eac varchar(2),
    de_cod_dst varchar(1),
    de_cod_per_vgn_ini varchar(5),
    ano_vigencia_desde decimal(4) as (convert(substring(de_cod_per_vgn_ini, 1, 4), unsigned integer)),
    de_cod_per_vgn_fin varchar(5),
    ano_vigencia_hasta decimal(4) as (convert(substring(de_cod_per_vgn_fin, 1, 4), unsigned integer)),
    de_ubc varchar(1),
    de_mon_avl_tot decimal(20,0),
    de_mon_avl_exe decimal(20,0),
    de_tip_avl_exe varchar(1),
    de_mon_avl_ter decimal(20,0),
    de_mon_avl_con decimal(20,0),
    de_cod_exen_1 varchar(3),
    de_cod_exen_2 varchar(3),
    de_ano_ter_exen_1 decimal(4,0),
    de_ano_ter_exen_2 decimal(4,0),
    de_cod_grp_cmn_excep varchar(1),
    de_otro varchar(4),
    de_ind_es_bcm varchar(1),
    de_ind_tiene_bcm varchar(1),
    de_ind_prd_padre varchar(1),
    de_eac_padre varchar(2),
    de_rol_cnp_padre varchar(15),
    de_tot_unid_padre decimal(4,0),
    de_tot_unid_bc1 decimal(4,0),
    de_tot_unid_bc2 decimal(4,0),
    de_tip_anul_sobret varchar(1),
    de_mon_avl_glo decimal(20,0),
    de_mon_avl_glo_ant decimal(20,0),
    de_area_homogenea varchar(6),
    de_ind_abandono varchar(1),
    de_per_ini_stasa varchar(5),
    de_ia_per_term varchar(5),
    porc_exe_1 decimal(9,3),
    porc_exe_2 decimal(9,3),
    de_piso_max decimal(3,0),
    de_marca_mun varchar(3),
    de_sup_terreno decimal(12,2)
);

alter table av30_stage.simpreeac add index idx_stgspre_cmn(de_cmn_cnp);
alter table av30_stage.simpreeac add index idx_stgspre_rol(rol);

create table av30_stage.nomina (
    comuna varchar(5),
    nombre_comuna varchar(100),
    conara varchar(5),
    manzana varchar(5),
    predio varchar(5),
    ubicacion varchar(5),
    cambio_ubicacion varchar(100),
    aplica_reavaluo varchar(5),
    aplica_sobretasa varchar(5),
    aplica_reavaluo_final varchar(5),
    aplica_sobretasa_final varchar(5),
    avaluo decimal(20,0),
    sobretasa decimal(20,0),
    rol varchar(15) as (concat(lpad(comuna, 5, '0'), lpad(manzana, 5, '0'), lpad(predio, 5, '0')))
);

create table av30_stage.coef_clasificacion_construccion_ml (
    variable varchar(100) not null,
    valor_modelo1 decimal(20,15) not null,
    valor_modelo2 decimal(20,15) not null,
    primary key (variable)
);

create table av30_stage.coef_valorizacion_construccion_ml (
    variable varchar(100) not null,
    valor_modelo1 decimal(20,15) not null,
    valor_modelo2 decimal(20,15) not null,
    primary key (variable)
);

-- obsoleto, ahora usamos av30_alges.predios_5000
create table av30_stage.predios_alges (
    rol varchar(15) not null,
    num_pisos int,
    unidades_en_bc int,
    vuc_alges decimal(20, 12),
    zona_norte int,
    zona_centro int,
    zona_sur int,
    zona_austral int,
    altura int,
    calidad_dummy int,
    calidad int,
    mtrl_acero int,
    mtrl_adobe int,
    mtrl_albanileria int,
    mtrl_hormigon int,
    mtrl_madera int,
    mtrl_prefabricado int,
    cons_0_1979 int,
    cons_1980_1999 int,
    cons_2000_2009 int,
    cons_2010_ int,
    dest_bodega_hab int,
    dest_comercio int,
    dest_equipamiento int,
    dest_estacionamiento int,
    dest_habitacional int,
    dest_oficina int,
    dest_otros int,
    dest_productivo int,
    vc_alges decimal(20, 12),
    vc_simple decimal(20, 12),
    p1 decimal(20, 15),
    p2 decimal(20, 15),
    primary key (rol)
);
