use avaluo20_stage;

truncate table stg_contribucion;

load data infile 'import/BRMAECONTOT.TXT' 
into table stg_contribucion
character set utf8
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
(cnt_comuna_actual,
 cnt_manzana_actual,
 cnt_predio_actual,
 cnt_pre_avl_total,
 cnt_pre_avl_exento,
 cnt_pre_avl_afecto,
 cnt_pre_avl_exe_ajus,
 cnt_reav_avl_total,
 cnt_reav_avl_exento,
 cnt_reav_avl_afecto,
 cnt_pre_neta,
 cnt_pre_adic,
 cnt_pre_sobretasa,
 cnt_pre_st_0275,
 cnt_pre_cuota_compara,
 cnt_pre_cbase,
 cnt_ind_cbase,
 cnt_pre_tot_pago,
 cnt_pre_concepto,
 cnt_reav1_neta,
 cnt_reav1_adic,
 cnt_reav1_sobretasa,
 cnt_reav1_tot_sinb,
 cnt_reav1_tot_pago,
 cnt_reav1_concepto,
 cnt_reav2_neta,
 cnt_reav2_adic,
 cnt_reav2_sobretasa,
 cnt_reav2_tot_sinb,
 cnt_reav2_tot_pago,
 cnt_reav2_concepto,
 cnt_cod_dst,
 cnt_cod_ubi,
 cnt_ano_termex,
 cnt_simu,
 cnt_si_sne,
 cnt_afec_cofcom,
 cnt_si_dfl2,
 cnt_futuras,
 cnt_area_homog,
 cnt_asociado,
 cnt_padre,
 cnt_tipo_carta,
 cnt_eac_origen,
 cnt_ah_origen,
 cnt_contrib_bam,
 cnt_cod_exe_1,
 cnt_ano_term_cod_1,
 cnt_cod_exe_2,
 cnt_ano_term_cod_2,
 cnt_num_rut,
 cnt_dv_rut,
 cnt_comuna_cnp,
 cnt_manzana_cnp,
 cnt_predio_cnp);

insert into avaluo20.log(texto) values('load_contribuciones.sql: load into stg_contribucion realizado');
commit;
