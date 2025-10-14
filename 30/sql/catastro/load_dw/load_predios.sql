-- 24/11/2023:
-- tuve que eliminar caracteres '\' del archivo BBRR_PREDIO_EAC.csv
-- para poder cargarlo

-- script python para limpiar caracteres '\'
with open('original.csv', 'r', encoding='utf-8') as infile, \
     open('cleaned.csv', 'w', encoding='utf-8') as outfile:
    for line in infile:
        outfile.write(line.replace('\\', '/'))

set autocommit = 0;
set unique_checks = 0;
set foreign_key_checks = 0;

set global innodb_flush_log_at_trx_commit=2;
set global sync_binlog=0;

truncate table av30_stage.predio;

alter table av30_stage.predio drop primary key;
alter table av30_stage.predio drop index idx_stgpre_cmn;
alter table av30_stage.predio drop index idx_stgpre_rol;

-- load data infile 'import/catastro/BBRR_PREDIO_EAC.csv'
-- load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/catastro/BBRR_PREDIO_EAC.csv'
load data infile 'C:/mysql-8.0.43-winx64/load/BBRR_PREDIO_EAC.csv'
into table av30_stage.predio
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    peac_eacs_codigo,
    pnb_comuna_cnp,
    pnb_manzana_cnp,
    pnb_predio_cnp,
    peac_grco_codigo,
    peac_ubicacion,
    peac_dest_codigo,
    @peac_ind_exencion_total,
    peac_ind_fallo,
    peac_ind_siniestro,
    peac_ind_otro_1,
    peac_ind_otro_2,
    peac_ind_otro_3,
    @peac_avaluo_lin_constr,
    @peac_avaluo_lin_tierra,
    @peac_avaluo_total,
    @peac_avaluo_agroindustrial,
    @peac_avaluo_casa_patronal,
    @peac_avaluo_exento,
    @peac_avaluo_oocc,
    @peac_avaluo_global,
    @peac_avaluo_redondeo,
    peac_tiex_codigo1,
    @peac_agno_term_exencion1,
    peac_tiex_codigo2,
    @peac_agno_term_exencion2,
    peac_peri_agno_vig_desde,
    peac_peri_semestre_vig_desde,
    @peac_peri_agno_vig_hasta,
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
    pren_comuna_cnp_padre,
    pren_manzana_cnp_padre,
    pren_predio_cnp_padre,
    peac_ind_renovacion_urbana,
    peac_ind_padre_hijo,
    peac_ind_copropiedad,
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
    peac_causal_anu_stasa,
    @peac_cas_anu_ano,
    @peac_cas_anu_sem,
    peac_causal_apli_stasa,
    @peac_cas_ini_ano,
    @peac_cas_ini_sem,
    @peac_cas_ter_ano,
    @peac_cas_ter_sem,
    @peac_cas_decrmu_num,
    @peac_cas_decrmu_ano,
    @peac_piso_maximo,
    @peac_marca_munic_1,
    @peac_marca_munic_2,
    @peac_marca_munic_3,
    @peac_marca_munic_4,
    peac_subdestino,
    @peri_agno_mes,
    @peac_fecha_carga_dw
)
set peac_agno_calculo_exencion = nullif(@peac_agno_calculo_exencion, ''),
    peac_agno_term_exencion1 = nullif(@peac_agno_term_exencion1, ''),
    peac_agno_term_exencion2 = nullif(@peac_agno_term_exencion2, ''),
    peac_agno_termino_oomm = nullif(@peac_agno_termino_oomm, ''),
    peac_avaluo_agroindustrial = nullif(@peac_avaluo_agroindustrial, ''),
    peac_avaluo_casa_patronal = nullif(@peac_avaluo_casa_patronal, ''),
    peac_avaluo_exento = nullif(@peac_avaluo_exento, ''),
    peac_avaluo_global = nullif(@peac_avaluo_global, ''),
    peac_avaluo_lin_constr = nullif(@peac_avaluo_lin_constr, ''),
    peac_avaluo_lin_tierra = nullif(@peac_avaluo_lin_tierra, ''),
    peac_avaluo_oocc = nullif(@peac_avaluo_oocc, ''),
    peac_avaluo_redondeo = nullif(@peac_avaluo_redondeo, ''),
    peac_avaluo_total = nullif(@peac_avaluo_total, ''),
    peac_cas_anu_ano = nullif(@peac_cas_anu_ano, ''),
    peac_cas_anu_sem = nullif(@peac_cas_anu_sem, ''),
    peac_cas_decrmu_ano = nullif(@peac_cas_decrmu_ano, ''),
    peac_cas_decrmu_num = nullif(@peac_cas_decrmu_num, ''),
    peac_cas_ini_ano = nullif(@peac_cas_ini_ano, ''),
    peac_cas_ini_sem = nullif(@peac_cas_ini_sem, ''),
    peac_cas_ter_ano = nullif(@peac_cas_ter_ano, ''),
    peac_cas_ter_sem = nullif(@peac_cas_ter_sem, ''),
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

alter table av30_stage.predio add
    primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp);

alter table av30_stage.predio add index idx_stgpre_cmn(comuna);
alter table av30_stage.predio add index idx_stgpre_rol(rol);
