use avaluo20_stage;

/* drop tables */

drop table if exists stg_bien_comun cascade;
drop table if exists stg_contribucion cascade;
drop table if exists stg_linea cascade;
drop table if exists stg_predio cascade;
drop table if exists stg_sim_bien_comun cascade;
drop table if exists stg_sim_linea cascade;
drop table if exists stg_sim_predio cascade;

/* create tables */

create table stg_bien_comun -- BRMAEBCM
(
    eac varchar(10),
    cmn_cnp varchar(5),
    comuna varchar(5) as (lpad(cmn_cnp, 5, '0')),
    mnz_cnp varchar(5),
    manzana varchar(5) as (lpad(mnz_cnp, 5, '0')),
    prd_cnp varchar(5),
    predio varchar(5) as (lpad(prd_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    eac_bc varchar(10),
    cmn_bc_cnp varchar(5),
    comuna_bc varchar(5) as (lpad(cmn_bc_cnp, 5, '0')),
    mnz_bc_cnp varchar(5),
    manzana_bc varchar(5) as (lpad(mnz_bc_cnp, 5, '0')),
    prd_bc_cnp varchar(5),
    predio_bc varchar(5) as (lpad(prd_bc_cnp, 5, '0')),
    rol_bc varchar(15) as (concat(comuna_bc, manzana_bc, predio_bc)),
    pos varchar(1),
    factor_prorrateo decimal(8,6),
    fecha_carga_dw datetime,
    periodo mediumint
);

alter table stg_bien_comun add index idx_stgbcm_cmn(comuna);
alter table stg_bien_comun add index idx_stgbcm_rol(rol);

create table stg_contribucion -- BRMAECONTOT
(
    cnt_comuna_actual varchar(5),
    comuna_actual varchar(5) as (lpad(cnt_comuna_actual, 5, '0')),
    cnt_manzana_actual varchar(5),
    manzana_actual varchar(5) as (lpad(cnt_manzana_actual, 5, '0')),
    cnt_predio_actual varchar(5),
    predio_actual varchar(5) as (lpad(cnt_predio_actual, 5, '0')),
    rol_actual varchar(15) as (concat(comuna_actual, manzana_actual, predio_actual)),
    cod_ubicacion varchar(5),
    cod_destino varchar(5),
    cnt_pre_avl_total decimal(20,0),
    cnt_pre_avl_exento decimal(20,0),
    cnt_pre_avl_afecto decimal(20,0),
    cnt_pre_avl_exe_ajus decimal(20,0),
    cnt_reav_avl_total decimal(20,0),
    cnt_reav_avl_exento decimal(20,0),
    cnt_reav_avl_afecto decimal(20,0),
    cnt_pre_neta decimal(20,0),
    cnt_pre_adic decimal(20,0),
    cnt_pre_sobretasa decimal(20,0),
    cnt_pre_st_0275 decimal(20,0),
    cnt_pre_cuota_compara decimal(20,0),
    cnt_pre_cbase decimal(20,0),
    cnt_ind_cbase decimal(20,0),
    cnt_pre_tot_pago decimal(20,0),
    cnt_pre_concepto varchar(1),
    cnt_reav1_neta decimal(20,0),
    cnt_reav1_adic decimal(20,0),
    cnt_reav1_sobretasa decimal(20,0),
    cnt_reav1_st_0275 decimal(20,0),
    cnt_reav1_tot_sinb decimal(20,0),
    cnt_reav1_tot_pago decimal(20,0),
    cnt_reav1_concepto varchar(1),
    cnt_reav2_neta decimal(20,0),
    cnt_reav2_adic decimal(20,0),
    cnt_reav2_sobretasa decimal(20,0),
    cnt_reav2_st_0275 decimal(20,0),
    cnt_reav2_tot_sinb decimal(20,0),
    cnt_reav2_tot_pago decimal(20,0),
    cnt_reav2_concepto varchar(1),
    cnt_cod_dst varchar(1),
    cnt_cod_ubi varchar(1),
    cnt_ano_termex decimal(4,0),
    cnt_simu varchar(2),
    cnt_si_sne varchar(1),
    cnt_afec_cofcom varchar(1),
    cnt_si_dfl2 varchar(1),
    cnt_futuras varchar(1),
    cnt_area_homog varchar(6),
    cnt_asociado varchar(1),
    cnt_padre varchar(1),
    cnt_tipo_carta varchar(1),
    cnt_eac_origen varchar(2),
    cnt_ah_origen varchar(6),
    cnt_contrib_bam decimal(20,0),
    cnt_cod_exe_1 varchar(3),
    cnt_ano_term_cod_1 decimal(4,0),
    cnt_cod_exe_2 varchar(3),
    cnt_ano_term_cod_2 decimal(4,0),
    cnt_num_rut varchar(8),
    cnt_dv_rut varchar(1),
    cnt_comuna_cnp varchar(5),
    cnt_manzana_cnp varchar(5),
    cnt_predio_cnp varchar(5),
    concepto varchar(5),
    afecto int,
    exento int,
    rol varchar(15) as (concat(cnt_comuna_cnp, cnt_manzana_cnp, cnt_predio_cnp))
);

alter table stg_contribucion add index idx_stgcnt_cmn(comuna_actual);
alter table stg_contribucion add index idx_stgcnt_rol(rol);
alter table stg_contribucion add index idx_stgcnt_rla(rol_actual);

create table stg_linea -- BRMAELINPRE
(
    dec_cmn_cnp varchar(5),
    comuna varchar(5) as (lpad(dec_cmn_cnp, 5, '0')),
    dec_mnz_cnp varchar(5),
    manzana varchar(5) as (lpad(dec_mnz_cnp, 5, '0')),
    dec_prd_cnp varchar(5),
    predio varchar(5) as (lpad(dec_prd_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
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
    det_aj_cod_excep varchar(2),
    fecha_carga_dw datetime,
    periodo mediumint
);

alter table avaluo20_stage.stg_linea add index idx_stgpre_cmn(comuna);
alter table avaluo20_stage.stg_linea add index idx_stgpre_rol(rol);

create table stg_predio -- BRMAEPREEAC
(
    de_cmn_cnp varchar(5),
    comuna varchar(5) as (lpad(de_cmn_cnp, 5, '0')),
    de_mnz_cnp varchar(5),
    manzana varchar(5) as (lpad(de_mnz_cnp, 5, '0')),
    de_prd_cnp varchar(5),
    predio varchar(5) as (lpad(de_prd_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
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
    de_sup_terreno decimal(12,2),
    tipo_camino varchar(25),
    distancia_camino mediumint,
    fecha_carga_dw datetime
);

alter table stg_predio add index idx_stgpre_cmn(comuna);
alter table stg_predio add index idx_stgpre_rol(rol);

create table stg_predio_ext -- DW_BR_PREDIO_NACIONAL_BASE_NOM
(
    cmn_cnp varchar(5),
    comuna varchar(5) as (lpad(cmn_cnp, 5, '0')),
    mnz_cnp varchar(5),
    manzana varchar(5) as (lpad(mnz_cnp, 5, '0')),
    prd_cnp varchar(5),
    predio varchar(5) as (lpad(prd_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    existencia varchar(5),
    ano_vigencia mediumint,
    semestre_vigencia mediumint,
    direccion varchar(100),
    poblacion varchar(100),
    direccion_postal varchar(100),
    cod_comuna_postal varchar(5),
    cod_postal varchar(5),
    rut_contribuyente varchar(20),
    dv_contribuyente varchar(3),
    rut_propietario varchar(20),
    dv_propietario varchar(3),
    nombre_propietario varchar(100),
    comuna_actual varchar(5),
    manzana_actual varchar(5),
    predio_actual varchar(5),
    ultimo_eac_aplicado varchar(5)
);

alter table stg_predio_ext add index idx_stgprx_rol(rol);

create table stg_sim_bien_comun -- SIMPARBCM
(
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

alter table stg_sim_bien_comun add index idx_stgsbcm_cmn(comuna);

create table stg_sim_linea -- SIMLINPRE
(
    dec_cmn_cnp varchar(5),
    dec_mnz_cnp varchar(5),
    dec_prd_cnp varchar(5),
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

alter table stg_sim_linea add index idx_stgslin_cmn(dec_cmn_cnp);
alter table stg_sim_linea add index idx_stgslin_rol(dec_cmn_cnp, dec_mnz_cnp, dec_prd_cnp);

create table stg_sim_predio
(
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

alter table stg_sim_predio add index idx_stgspre_cmn(de_cmn_cnp);

create table stg_sobretasa
(
    rol varchar(15) not null
);

create table stg_predio_eac
(
    comuna varchar(5) not null,
    manzana varchar(5) not null,
    predio varchar(5) not null,
    rol varchar(15) as (concat(comuna, manzana, predio)),
    eac varchar(2) not null
);

alter table stg_predio_eac add unique index idx_stgpreeac(rol);
