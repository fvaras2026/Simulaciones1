set autocommit = 0;
set unique_checks = 0;
set foreign_key_checks = 0;

set global innodb_flush_log_at_trx_commit=2;
set global sync_binlog=0;

truncate table av30_stage.linea;

alter table av30_stage.linea drop primary key;
alter table av30_stage.linea drop index idx_stglin_cmn;
alter table av30_stage.linea drop index idx_stglin_rol;

-- load data infile 'import/catastro/BBRR_MAESTRO_LINEAS.csv'
load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/catastro/BBRR_MAESTRO_LINEAS.csv'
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
;

alter table av30_stage.linea add primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp, lp_tipo_linea, lp_numero);
alter table av30_stage.linea add index idx_stglin_cmn(comuna);
alter table av30_stage.linea add index idx_stglin_rol(rol);
