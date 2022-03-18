-- contribuciones

load data infile 'import/BRMAECONTOT.txt' 
into table sim_contribuciones2
character set utf8
fields terminated by '|'
lines terminated by '\n'
(@cod_comuna,
 @manzana,
 @predio,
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
 
 cont_neta_1_ext,
 cont_adicional,
 cont_sobretasa_ext,
 cont_sin_benef_alza_gradual,
 
 cuota1_ext,
 
 @cnt_reav1_concepto,
 
 cont_neta_2_ext,
 
 @cnt_reav2_adic,
 @cnt_reav2_sobretasa,
 @cnt_reav2_tot_sinb,
 
 cuota2_ext,
 
 @cnt_reav2_concepto,
 @cnt_cod_dst,
 @cnt_cod_ubi,
 @cnt_ano_termex,
 @cnt_simu,
 @cnt_si_sne,
 @cnt_afec_cofcom,
 @cnt_si_dfl2,
 @cnt_futuras,
 @cnt_area_homog,
 @cnt_asociado,
 @cnt_padre,
 @cnt_tipo_carta,
 @cnt_eac_origen,
 @cnt_ah_origen,
 @cnt_contrib_bam,
 @cnt_cod_exe_1,
 @cnt_ano_term_cod_1,
 @cnt_cod_exe_2,
 @cnt_ano_term_cod_2,
 @cnt_num_rut,
 @cnt_dv_rut,
 @cnt_comuna_cnp,
 @cnt_manzana_cnp,
 @cnt_predio_cnp
 )
set 
 id_simulacion = 53, 
 rol = concat(@cnt_comuna_cnp, @cnt_manzana_cnp, @cnt_predio_cnp)
;

insert into log(texto) values('load_brmaecontot.sql: load into sim_contribuciones2 realizado');
commit;
