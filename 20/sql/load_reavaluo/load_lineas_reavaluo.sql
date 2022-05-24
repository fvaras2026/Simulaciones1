use avaluo20_stage;

truncate table stg_sim_linea;

load data infile 'import/SIMLINPRE-REAV-2022.txt' 
into table stg_sim_linea
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(dec_cmn_cnp,
 dec_mnz_cnp,
 dec_prd_cnp,
 dec_cod_eac,
 dec_tipo_lin,
 dec_nro,
 @dec_avaluo,
 dec_cod_cls_cons,
 @dec_cod_cld_cons,
 @dec_ano_cons,
 @dec_sup_vol,
 dec_nro_piso,
 @dec_cfc_gui_cmr,
 @dec_cfc_crr_cmr,
 @dec_cfc_otro,
 @dec_cfc_dep,
 @dec_cod_dst,
 @dec_cod_cnd_esp,
 @dec_cod_est_cons_agr,
 @des_sup,
 @des_tipo_lna_trr,
 @des_cod_sec_cmn_agr,
 @des_cod_tip_exn,
 @des_cod_suelo,
 @det_cfc_gui,
 @det_cfc_crr,
 @det_frn,
 @det_fondo,
 @det_ind_geo, 
 @det_cfc_uso_exclu,
 @det_cod_ah,
 @det_aj_sup,
 @det_aj_ff,
 @det_aj_alt,
 @det_aj_fac_excep,
 @det_aj_cod_excep,
 @columna_adicional) -- hay un | de mas al final...
set 
 dec_avaluo = nullif(replace(trim(@dec_avaluo), '.', ''), ''),
 dec_cod_cld_cons = case when @dec_cod_cld_cons = ';' then 0 else @dec_cod_cld_cons end,
 dec_ano_cons = nullif(nullif(trim(@dec_ano_cons), ''), '0'),
 dec_sup_vol = nullif(nullif(replace(trim(@dec_sup_vol), '.', ''), ''), '0'),
 dec_cfc_gui_cmr = nullif(replace(replace(trim(@dec_cfc_gui_cmr), '.', ''), ',', '.'), ''),
 dec_cfc_crr_cmr = nullif(replace(replace(trim(@dec_cfc_crr_cmr), '.', ''), ',', '.'), ''),
 dec_cfc_otro = nullif(replace(replace(trim(@dec_cfc_otro), '.', ''), ',', '.'), ''),
 dec_cfc_dep = nullif(replace(replace(trim(@dec_cfc_dep), '.', ''), ',', '.'), ''),
 dec_cod_dst = nullif(trim(@dec_cod_dst), ''),
 dec_cod_cnd_esp = nullif(trim(@dec_cod_cnd_esp), ''),
 dec_cod_est_cons_agr = nullif(trim(@dec_cod_est_cons_agr), ''),
 des_sup = nullif(replace(replace(trim(@des_sup), '.', ''), ',', '.'), ''),
 des_tipo_lna_trr = nullif(trim(@des_tipo_lna_trr), ''),
 des_cod_sec_cmn_agr = nullif(trim(@des_cod_sec_cmn_agr), ''),
 des_cod_tip_exn = nullif(trim(@des_cod_tip_exn), ''),
 des_cod_suelo = nullif(trim(@des_cod_suelo), ''),
 det_cfc_gui = nullif(replace(replace(trim(@det_cfc_gui), '.', ''), ',', '.'), ''),
 det_cfc_crr = nullif(replace(replace(trim(@det_cfc_crr), '.', ''), ',', '.'), ''),
 det_frn = nullif(replace(replace(trim(@det_frn), '.', ''), ',', '.'), ''),
 det_fondo = nullif(trim(@det_fondo), ''),
 det_ind_geo = nullif(trim(@det_ind_geo), ''),
 det_cfc_uso_exclu = nullif(nullif(replace(replace(trim(@det_cfc_uso_exclu), '.', ''), ',', '.'), ''), '.'),
 det_cod_ah = nullif(trim(@det_cod_ah), ''),
 det_aj_sup = nullif(replace(replace(trim(@det_aj_sup), '.', ''), ',', '.'), ''),
 det_aj_ff = nullif(replace(replace(trim(@det_aj_ff), '.', ''), ',', '.'), ''),
 det_aj_alt = nullif(replace(replace(trim(@det_aj_alt), '.', ''), ',', '.'), ''),
 det_aj_fac_excep = nullif(nullif(replace(replace(trim(@det_aj_fac_excep), '.', ''), ',', '.'), ''), '.'),
 det_aj_cod_excep = nullif(trim(@det_aj_cod_excep), '');

insert into avaluo20.log(texto) values('load_lineas_reavaluo.sql: load into stg_sim_linea realizado');
commit;
