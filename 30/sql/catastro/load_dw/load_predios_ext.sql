truncate table av30_stage.predio_ext;

alter table av30_stage.predio_ext drop primary key;
alter table av30_stage.predio_ext drop index idx_stgprx_rol;

-- load data infile '/Users/Shared/BBRR_PREDIO_NACIONAL.csv'
load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/catastro/BBRR_PREDIO_NACIONAL.csv'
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
    pnb_agno_cbr,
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
;

alter table av30_stage.predio_ext
    add primary key(pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp),
    add index idx_stgprx_rol(rol);
