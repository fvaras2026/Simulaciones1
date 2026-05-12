SQL_CATASTRO_BBCC_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_stage.bien_comun
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    eac,
    cmn_cnp,
    mnz_cnp,
    prd_cnp,
    cmn_bc_cnp,
    mnz_bc_cnp,
    prd_bc_cnp,
    factor_prorrateo,
    @pos,
    @fecha_carga_dw,
    @periodo
)
set 
    pos = nullif(@pos, ''),
    fecha_carga_dw = str_to_date(@fecha_carga_dw,'%d%b%Y:%T.%f'),
    periodo = nullif(@periodo, '')
'''

SQL_CATASTRO_GIRO_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_stage.giro
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    comuna_actual,
    manzana_actual,
    predio_actual,
    @neta_sem,
    @adicional_sem,
    @sobretasa_sem,
    @sobret_0275_sem,
    @aseo_sem
)
set neta_sem = nullif(@neta_sem, ''),
    adicional_sem = nullif(@adicional_sem, ''),
    sobretasa_sem = nullif(@sobretasa_sem, ''),
    sobret_0275_sem = nullif(@sobret_0275_sem, ''),
    aseo_sem = nullif(@aseo_sem, '')
'''

SQL_CATASTRO_LINEA_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_stage.linea
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    peac_eacs_codigo,
    pnb_comuna_cnp,
    pnb_manzana_cnp,
    pnb_predio_cnp,
    lp_tipo_linea,
    lp_numero,
    @lp_avaluo_total,
    @lp_agno_construccion,
    @lp_superficie_volumen,
    @lp_numero_pisos,
    @lp_coef_guia_com,
    @lp_coef_corrector_com,
    @lp_otro_coef,
    @lp_superficie,
    @lp_coef_guia,
    @lp_frente,
    @lp_fondo,
    @lp_coef_uso_exclusivo,
    @lp_coef_corrector_terr,
    @lp_coes_codigo,
    @lp_tiex_codigo,
    @lp_zdcs_codigo,
    @lp_dest_codigo,
    @lp_caco,
    @lp_clco_codigo,
    @lp_esco_codigo,
    @lp_seco_codigo,
    @lp_clss_codigo,
    @lp_coef_edad_construccion,
    @lp_aj_superf,
    @lp_aj_frefondo,
    @lp_aj_altura,
    @lp_aj_cexcep_fac,
    @lp_aj_cexcep_cod,
    @lp_fecha_carga_dw,
    peri_agno_mes
)
set lp_avaluo_total = nullif(@lp_avaluo_total, ''),
    lp_agno_construccion = nullif(@lp_agno_construccion, ''),
    lp_superficie_volumen = nullif(@lp_superficie_volumen, ''),
    lp_numero_pisos = nullif(@lp_numero_pisos, ''),
    lp_coef_guia_com = nullif(@lp_coef_guia_com, ''),
    lp_coef_corrector_com = nullif(@lp_coef_corrector_com, ''),
    lp_otro_coef = nullif(@lp_otro_coef, ''),
    lp_superficie = nullif(@lp_superficie, ''),
    lp_coef_guia = nullif(@lp_coef_guia, ''),
    lp_frente = nullif(@lp_frente, ''),
    lp_fondo = nullif(@lp_fondo, ''),
    lp_coef_uso_exclusivo = nullif(@lp_coef_uso_exclusivo, ''),
    lp_coef_corrector_terr = nullif(@lp_coef_corrector_terr, ''),
    lp_coes_codigo = nullif(@lp_coes_codigo, ''),
    lp_tiex_codigo = nullif(@lp_tiex_codigo, ''),
    lp_zdcs_codigo = nullif(@lp_zdcs_codigo, ''),
    lp_dest_codigo = nullif(@lp_dest_codigo, ''),
    lp_caco = nullif(@lp_caco, ''),
    lp_clco_codigo = nullif(@lp_clco_codigo, ''),
    lp_esco_codigo = nullif(@lp_esco_codigo, ''),
    lp_seco_codigo = nullif(@lp_seco_codigo, ''),
    lp_clss_codigo = nullif(@lp_clss_codigo, ''),
    lp_coef_edad_construccion = nullif(@lp_coef_edad_construccion, ''),
    lp_aj_superf = nullif(@lp_aj_superf, ''),
    lp_aj_frefondo = nullif(@lp_aj_frefondo, ''),
    lp_aj_altura = nullif(@lp_aj_altura, ''),
    lp_aj_cexcep_fac = nullif(@lp_aj_cexcep_fac, ''),
    lp_aj_cexcep_cod = nullif(@lp_aj_cexcep_cod, ''),
    lp_fecha_carga_dw = @lp_fecha_carga_dw,
    fecha_registro = str_to_date(@lp_fecha_carga_dw,'%d%b%Y:%T.%f')
'''

'''
Antes de insertar archivo, se corrigen caracteres '\\' -> '/':
mv BBRR_PREDIO_EAC.csv BBRR_PREDIO_EAC.csv.bak
tr '\\' '/' < BBRR_PREDIO_EAC.csv.bak > BBRR_PREDIO_EAC.csv
'''

SQL_CATASTRO_PREDIO_EAC_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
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
'''

'''
Antes de insertar archivo, se corrigen caracteres '\\' -> '/':
mv BBRR_PREDIO_NACIONAL.csv BBRR_PREDIO_NACIONAL.csv.bak
tr '\\' '/' < BBRR_PREDIO_NACIONAL.csv.bak > BBRR_PREDIO_NACIONAL.csv
'''

SQL_CATASTRO_PREDIO_NACIONAL_INSERT_ARCHIVO = r'''
load data infile '{archivo}' 
into table av30_stage.predio_ext
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    pnb_comuna_cnp,
    pnb_manzana_cnp,
    pnb_predio_cnp,
    pnb_ind_existencia,
    pnb_agno_vigencia,
    pnb_sem_vigencia,
    @pnb_fojas_cbr,
    @pnb_numero_cbr,
    @pnb_agno_cbr,
    @pnb_fecha_cbr,
    @pnb_comu_codigo_postal,
    @pnb_cod_postal_postal,
    @pnb_cod_postal_predial,
    @pnb_direccion_postal,
    @pnb_direccion_predial,
    @pnb_pob_villa_predial,
    @pnb_cont_rut,
    @pnb_cont_dv,
    @pnb_prop_rut,
    @pnb_prop_dv_rut,
    @pnb_prop_nombre,
    pnb_comuna_cnp_matriz,
    pnb_manzana_cnp_matriz,
    pnb_predio_cnp_matriz,
    pnb_comuna_actual,
    pnb_manzana_actual,
    pnb_predio_actual,
    pnb_ultimo_eac_aplicado,
    pnb_pago_contribucion,
    @pnb_perm_edif_num,
    @pnb_perm_edif_fecha,
    @pnb_recep_num,
    @pnb_recep_fecha,
    @pnb_decre_term_num,
    @pnb_decre_term_fecha,
    peri_agno_mes,
    pnb_fecha_carga_dw
)
set pnb_fojas_cbr = nullif(@pnb_fojas_cbr, ''),
    pnb_numero_cbr = nullif(@pnb_numero_cbr, ''),
    pnb_agno_cbr = nullif(@pnb_agno_cbr, ''),
    pnb_fecha_cbr = nullif(@pnb_fecha_cbr, ''),
    pnb_comu_codigo_postal = nullif(@pnb_comu_codigo_postal, ''),
    pnb_cod_postal_postal = nullif(@pnb_cod_postal_postal, ''),
    pnb_cod_postal_predial = nullif(@pnb_cod_postal_predial, ''),
    pnb_direccion_postal = nullif(@pnb_direccion_postal, ''),
    pnb_direccion_predial = nullif(@pnb_direccion_predial, ''),
    pnb_pob_villa_predial = nullif(@pnb_pob_villa_predial, ''),
    pnb_cont_rut = nullif(@pnb_cont_rut, ''),
    pnb_cont_dv = nullif(@pnb_cont_dv, ''),
    pnb_prop_rut = nullif(@pnb_prop_rut, ''),
    pnb_prop_dv_rut = nullif(@pnb_prop_dv_rut, ''),
    pnb_prop_nombre = nullif(@pnb_prop_nombre, ''),
    pnb_perm_edif_num = nullif(@pnb_perm_edif_num, ''),
    pnb_perm_edif_fecha = nullif(@pnb_perm_edif_fecha, ''),
    pnb_recep_num = nullif(@pnb_recep_num, ''),
    pnb_recep_fecha = nullif(@pnb_recep_fecha, ''),
    pnb_decre_term_num = nullif(@pnb_decre_term_num, ''),
    pnb_decre_term_fecha = nullif(@pnb_decre_term_fecha, '')
'''
