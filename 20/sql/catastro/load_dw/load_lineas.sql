use avaluo20_stage;

truncate table stg_linea;

-- load data infile 'import/catastro/lineas.csv'
load data infile 'import/catastro/BBRR_MAESTRO_LINEAS.csv'
into table stg_linea
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
 dec_cod_eac,
 dec_cmn_cnp,
 dec_mnz_cnp,
 dec_prd_cnp,
 dec_tipo_lin,
 dec_nro,
 @dec_avaluo,
 @dec_ano_cons,
 @dec_sup_vol,
 @dec_nro_piso,
 @dec_cfc_gui_cmr,
 @dec_cfc_crr_cmr,
 @dec_cfc_otro,
 @des_sup,
 @det_cfc_gui,
 @det_frn,
 @det_fondo,
 @det_cfc_uso_exclu,
 @det_cfc_crr,
 @dec_cod_cnd_esp,
 @des_cod_tip_exn,
 det_cod_ah,
 @dec_cod_dst,
 @dec_cod_cld_cons,
 @dec_cod_cls_cons,
 @dec_cod_est_cons_agr,
 @des_cod_sec_cmn_agr, 
 @lp_clss_codigo,
 @dec_cfc_dep,
 @det_aj_sup,
 @det_aj_ff,
 @det_aj_alt,
 @det_aj_fac_excep,
 @det_aj_cod_excep,
 @fecha_carga_dw,
 @periodo)
set 
 dec_avaluo = nullif(@dec_avaluo, ''),
 dec_ano_cons = nullif(@dec_ano_cons, ''),
 dec_sup_vol = nullif(@dec_sup_vol, ''),
 dec_nro_piso = nullif(@dec_nro_piso, ''),
 dec_cfc_gui_cmr = nullif(@dec_cfc_gui_cmr, ''),
 dec_cfc_crr_cmr = nullif(@dec_cfc_crr_cmr, ''),
 dec_cfc_otro = nullif(@dec_cfc_otro, ''),
 des_sup = nullif(@des_sup, ''),
 det_cfc_gui = nullif(@det_cfc_gui, ''),
 det_frn = nullif(@det_frn, ''),
 det_fondo = nullif(@det_fondo, ''),
 det_cfc_uso_exclu = nullif(@det_cfc_uso_exclu, ''),
 det_cfc_crr = nullif(@det_cfc_crr, ''),
 dec_cod_cnd_esp = nullif(@dec_cod_cnd_esp, ''),
 des_cod_tip_exn = nullif(@des_cod_tip_exn, ''),
 dec_cod_dst = nullif(@dec_cod_dst, ''),
 dec_cod_cld_cons = nullif(@dec_cod_cld_cons, ''),
 dec_cod_cls_cons = nullif(@dec_cod_cls_cons, ''),
 dec_cod_est_cons_agr = nullif(@dec_cod_est_cons_agr, ''),
 des_cod_sec_cmn_agr = nullif(@des_cod_sec_cmn_agr, ''),
 dec_cfc_dep = nullif(@dec_cfc_dep, ''),
 det_aj_sup = nullif(@det_aj_sup, ''),
 det_aj_ff = nullif(@det_aj_ff, ''),
 det_aj_alt = nullif(@det_aj_alt, ''),
 det_aj_fac_excep = nullif(@det_aj_fac_excep, ''),
 det_aj_cod_excep = lpad(nullif(@det_aj_cod_excep, ''), 2, '0'),
 fecha_carga_dw = str_to_date(@fecha_carga_dw,'%d%b%Y:%T.%f'),
 periodo = nullif(@periodo, '')
 ;

insert into avaluo20.log(texto) values('load_lineas_csv.sql: load into stg_linea realizado');
commit;
