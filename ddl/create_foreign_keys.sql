alter table area_homogenea 
 add index ixfk_area_homogenea_simulaci02 ();

alter table area_homogenea 
 add index ixfk_area_homogenea_simulaci03 (simulacion, num_eac);

alter table area_homogenea 
 add index ixfk_area_homogenea_simulacion ();

alter table area_homogenea 
 add index ixfk_valor_constru_simula01 ();

alter table beneficio_adulto_mayor 
 add index ixfk_avaluo_predio_simulacion (simulacion, num_eac);

alter table beneficio_adulto_mayor 
 add index ixfk_beneficio_adulto__co01 (cod_comuna);

alter table beneficio_adulto_mayor 
 add index ixfk_contribucion_avaluo_01 (num_eac, rol, simulacion);

alter table beneficio_adulto_mayor 
 add index ixfk_reavaluo_predio_pred01 (num_eac, rol);

alter table beneficio_adulto_mayor 
 add index ixfk_reavaluo_predio_simu01 ();

alter table calidad 
 add index ixfk_calidad_clase (cod_clase, num_eac, simulacion);

alter table calidad 
 add index ixfk_calidad_cons_clase_c01 ();

alter table calidad 
 add index ixfk_valor_constru_simula01 ();

alter table calidad_linea 
 add index ixfk_caso_excepcional_linea (num_eac, rol);

alter table calidad_linea 
 add index ixfk_caso_excepcional_sim01 (simulacion, num_eac);

alter table calidad_linea 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table calidad_linea 
 add index ixfk_factor_comercial_linea (num_linea, num_eac, rol);

alter table calidad_linea 
 add index ixfk_factor_comercial_predio (rol);

alter table calidad_linea 
 add index ixfk_factor_predio_comuna (cod_comuna);

alter table calidad_linea 
 add index ixfk_factores_pre_area_ho01 (num_eac, simulacion);

alter table calidad_linea 
 add index ixfk_factores_pre_excepci01 (num_eac, simulacion);

alter table clase 
 add index ixfk_clase_simulacion (simulacion, num_eac);

alter table clase 
 add index ixfk_valor_constru_simula01 ();

alter table comuna 
 add index ixfk_valor_constru_simula01 ();

alter table comuna_area_homogenea 
 add index ixfk_valor_suelo_area_hom01 ();

alter table comuna_area_homogenea 
 add index ixfk_valor_suelo_comuna (cod_comuna);

alter table comuna_area_homogenea 
 add index ixfk_valor_suelo_simulacion ();

alter table comuna_area_homogenea 
 add index ixfk_valor_terren_area_ho01 (cod_ah);

alter table comuna_area_homogenea 
 add index ixfk_valor_terren_area_ho02 (cod_ah);

alter table comuna_area_homogenea 
 add index ixfk_valor_terren_area_ho03 (cod_ah, num_eac, simulacion);

alter table comuna_grupo_comunal 
 add index ixfk_comuna_grupo_comunal01 (cod_comuna);

alter table comuna_grupo_comunal 
 add index ixfk_comuna_grupo_grupo_c01 ();

alter table comuna_grupo_comunal 
 add index ixfk_comuna_grupo_grupo_c02 (cod_grupo_comunal);

alter table comuna_grupo_comunal 
 add index ixfk_comuna_grupo_grupo_c03 (cod_grupo_comunal);

alter table comuna_grupo_comunal 
 add index ixfk_comuna_grupo_grupo_c04 (cod_grupo_comunal, num_eac, simulacion);

alter table condicion_linea_construccion 
 add index ixfk_comuna_grupo_comunal01 ();

alter table condicion_linea_construccion 
 add index ixfk_comuna_grupo_grupo_c01 (cod_condicion);

alter table condicion_linea_construccion 
 add index ixfk_excepcion_linea_simu01 (simulacion, num_eac);

alter table condicion_linea_construccion 
 add index ixfk_grupo_comunal_simulaci02 (simulacion, num_eac);

alter table condicion_linea_construccion 
 add index ixfk_grupo_comunal_simulacion ();

alter table destino 
 add index ixfk_valor_constru_simula01 ();

alter table eac 
 add index ixfk_eac_rol ();

alter table eac_base 
 add index ixfk_eac_base_simu_simula01 ();

alter table eac_base 
 add index ixfk_eac_base_simulacion_eac (num_eac);

alter table eac_base 
 add index ixfk_eac_base_simulacion_eac02 (num_eac_base);

alter table exencion 
 add index ixfk_comuna_grupo_comunal01 ();

alter table exencion 
 add index ixfk_comuna_grupo_grupo_c01 (cod_exencion);

alter table exencion 
 add index ixfk_excepcion_linea_simu01 ();

alter table exencion 
 add index ixfk_exencion_simulacion ();

alter table exencion 
 add index ixfk_grupo_comunal_simulaci02 ();

alter table exencion 
 add index ixfk_grupo_comunal_simulacion ();

alter table exencion_predio 
 add index ixfk_caso_excepcional_linea (num_eac, rol);

alter table exencion_predio 
 add index ixfk_caso_excepcional_sim01 (simulacion, num_eac);

alter table exencion_predio 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table exencion_predio 
 add index ixfk_exencion_predio_exencion (cod_exencion);

alter table exencion_predio 
 add index ixfk_exencion_predio_pred01 (num_eac, rol);

alter table exencion_predio 
 add index ixfk_exencion_predio_simu01 (simulacion, num_eac);

alter table exencion_predio 
 add index ixfk_factor_predio_comuna ();

alter table exencion_predio 
 add index ixfk_factores_pre_area_ho01 (num_eac, simulacion);

alter table exencion_predio 
 add index ixfk_factores_pre_excepci01 (cod_exencion, num_eac, simulacion);

alter table exencion_predio 
 add index ixfk_factores_pred_simula01 (simulacion, num_eac);

alter table exencion_predio 
 add index ixfk_factores_predio_ah_predio (rol);

alter table factor_altura 
 add index ixfk_coef_altura_comuna_a01 (cod_comuna, cod_ah, num_eac, simulacion);

alter table factor_altura 
 add index ixfk_coef_altura_predio_eac (num_eac);

alter table factor_altura 
 add index ixfk_coef_altura_simulacion (simulacion, num_eac);

alter table factor_altura 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table factor_avaluo_global 
 add index ixfk_factor_avaluo_global_eac (num_eac_origen);

alter table factor_avaluo_global 
 add index ixfk_factor_avaluo_simula01 (simulacion, num_eac);

alter table factor_comercial 
 add index ixfk_caso_excepcional_linea (num_eac, rol);

alter table factor_comercial 
 add index ixfk_caso_excepcional_sim01 (simulacion, num_eac);

alter table factor_comercial 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table factor_comercial 
 add index ixfk_factor_comercial_linea (num_linea, num_eac, rol);

alter table factor_comercial 
 add index ixfk_factor_comercial_predio (rol);

alter table factor_comercial 
 add index ixfk_factor_predio_comuna (cod_comuna);

alter table factor_comercial 
 add index ixfk_factores_pre_area_ho01 (num_eac, simulacion);

alter table factor_comercial 
 add index ixfk_factores_pre_excepci01 (num_eac, simulacion);

alter table factor_frente_fondo 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table factor_predio_ah 
 add index ixfk_caso_excepcional_linea (num_eac, rol);

alter table factor_predio_ah 
 add index ixfk_caso_excepcional_sim01 (simulacion, num_eac);

alter table factor_predio_ah 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table factor_predio_ah 
 add index ixfk_factor_predio_comuna (cod_comuna);

alter table factor_predio_ah 
 add index ixfk_factores_pre_area_ho01 (cod_ah, num_eac, simulacion);

alter table factor_predio_ah 
 add index ixfk_factores_pre_excepci01 (cod_excepcion, num_eac, simulacion);

alter table factor_predio_ah 
 add index ixfk_factores_pred_simula01 (simulacion, num_eac);

alter table factor_predio_ah 
 add index ixfk_factores_predio_ah_predio (rol);

alter table factor_superficie 
 add index ixfk_coef_superfi_comuna_01 (cod_comuna, cod_ah, num_eac, simulacion);

alter table factor_superficie 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table grupo_comunal 
 add index ixfk_comuna_grupo_comunal01 ();

alter table grupo_comunal 
 add index ixfk_comuna_grupo_grupo_c01 (cod_grupo_comunal);

alter table grupo_comunal 
 add index ixfk_grupo_comunal_simulaci02 (simulacion, num_eac);

alter table grupo_comunal 
 add index ixfk_grupo_comunal_simulacion ();

alter table linea 
 add index ixfk_linea_area_homogenea ();

alter table linea 
 add index ixfk_linea_calidad ();

alter table linea 
 add index ixfk_linea_predio_eac (num_eac, rol);

alter table mapeo_clase_calidad 
 add index ixfk_mapeo_clase_calidad_01 ();

alter table mapeo_clase_calidad 
 add index ixfk_mapeo_clase_calidad_02 ();

alter table mapeo_clase_calidad 
 add index ixfk_mapeo_clase_calidad_03 ();

alter table mapeo_clase_calidad 
 add index ixfk_mapeo_clase_calidad_04 (num_eac, calidad, simulacion, cod_clase);

alter table mapeo_clase_calidad 
 add index ixfk_mapeo_clase_calidad_05 (num_eac_origen, calidad_origen, cod_clase_origen);

alter table mapeo_clase_calidad 
 add index ixfk_mapeo_clase_calidad_06 (num_eac, calidad, simulacion, cod_clase);

alter table mapeo_clase_calidad 
 add index ixfk_mapeo_clase_calidad_eac (num_eac_origen);

alter table participacion_bien_comun 
 add index ixfk_table1_predio_eac (num_eac, rol_bien_comun);

alter table participacion_bien_comun 
 add index ixfk_table1_predio_eac02 (num_eac, rol_predio);

alter table piso_comuna 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table piso_comuna 
 add index ixfk_piso_comuna_comuna (cod_comuna);

alter table predio 
 add index ixfk_predio_comuna (cod_comuna);

alter table predio_compuesto 
 add index ixfk_predio_compuesto_pre01 (num_eac, rol_predio);

alter table predio_compuesto 
 add index ixfk_predio_compuesto_pre02 (num_eac, rol_parte);

alter table predio_compuesto 
 add index ixfk_table1_predio_eac (num_eac, rol_parte);

alter table predio_compuesto 
 add index ixfk_table1_predio_eac02 (num_eac, rol_predio);

alter table predio_eac 
 add index ixfk_predio_eac_area_homogenea ();

alter table predio_eac 
 add index ixfk_predio_eac_destino (cod_destino);

alter table predio_eac 
 add index ixfk_predio_eac_eac (num_eac);

alter table predio_eac 
 add index ixfk_predio_eac_exencion (cod_exencion1);

alter table predio_eac 
 add index ixfk_predio_eac_exencion02 (cod_exencion2);

alter table predio_eac 
 add index ixfk_predio_eac_predio (rol);

alter table propiedad 
 add index ixfk_propiedad_predio (rol);

alter table sim_contribucion 
 add index ixfk_avaluo_predio_simulacion (simulacion, num_eac);

alter table sim_contribucion 
 add index ixfk_contribucion_avaluo_01 (num_eac, rol, simulacion);

alter table sim_contribucion 
 add index ixfk_reavaluo_predio_pred01 (num_eac, rol);

alter table sim_contribucion 
 add index ixfk_reavaluo_predio_simu01 ();

alter table sim_linea 
 add index ixfk_avaluo_linea_area_ho01 ();

alter table sim_linea 
 add index ixfk_avaluo_linea_area_ho02 (cod_ah, num_eac, simulacion);

alter table sim_linea 
 add index ixfk_avaluo_linea_avaluo_01 (num_eac, simulacion, rol);

alter table sim_linea 
 add index ixfk_avaluo_linea_calidad (num_eac, calidad, simulacion, cod_clase);

alter table sim_linea 
 add index ixfk_avaluo_linea_excepci01 (cod_excepcion, num_eac, simulacion);

alter table sim_linea 
 add index ixfk_reavaluo_lin_reavalu01 (num_eac, rol);

alter table sim_linea 
 add index ixfk_reavaluo_linea_linea (num_linea, num_eac, rol);

alter table sim_linea 
 add index ixfk_sim_linea_condicion_01 (cod_condicion, num_eac, simulacion);

alter table sim_participacion_bien_comun 
 add index ixfk_sim_participa_sim_pr01 (num_eac, simulacion);

alter table sim_participacion_bien_comun 
 add index ixfk_sim_participa_sim_pr02 (num_eac, simulacion, rol_predio);

alter table sim_participacion_bien_comun 
 add index ixfk_sim_participa_sim_pr03 (num_eac, simulacion, rol_bien_comun);

alter table sim_participacion_bien_comun 
 add index ixfk_table1_predio_eac (num_eac, rol_bien_comun);

alter table sim_participacion_bien_comun 
 add index ixfk_table1_predio_eac02 (num_eac, rol_predio);

alter table sim_predio 
 add index ixfk_avaluo_predio_exencion (cod_exencion1);

alter table sim_predio 
 add index ixfk_avaluo_predio_exencion02 (cod_exencion2);

alter table sim_predio 
 add index ixfk_avaluo_predio_simulacion (simulacion, num_eac);

alter table sim_predio 
 add index ixfk_reavaluo_predio_pred01 (num_eac, rol);

alter table sim_predio 
 add index ixfk_reavaluo_predio_simu01 ();

alter table sim_predio 
 add index ixfk_sim_predio_destino (cod_destino);

alter table sim_predio_compuesto 
 add index ixfk_predio_compuesto_pre01 (num_eac, rol_predio);

alter table sim_predio_compuesto 
 add index ixfk_predio_compuesto_pre02 (num_eac, rol_parte);

alter table sim_predio_compuesto 
 add index ixfk_sim_predio_co_sim_pr01 (num_eac, simulacion, rol_predio);

alter table sim_predio_compuesto 
 add index ixfk_sim_predio_co_sim_pr02 (num_eac, simulacion, rol_parte);

alter table sim_predio_compuesto 
 add index ixfk_sim_predio_co_simula01 (simulacion, num_eac);

alter table sim_predio_compuesto 
 add index ixfk_table1_predio_eac (num_eac, rol_parte);

alter table sim_predio_compuesto 
 add index ixfk_table1_predio_eac02 (num_eac, rol_predio);

alter table simulacion 
 add index ixfk_simulacion_e02 (num_eac);

alter table simulacion 
 add index ixfk_simulacion_eac ();

alter table sobretasa_predio 
 add index ixfk_caso_excepcional_linea (num_eac, rol);

alter table sobretasa_predio 
 add index ixfk_caso_excepcional_sim01 (simulacion, num_eac);

alter table sobretasa_predio 
 add index ixfk_correccion_fr_simula01 (simulacion, num_eac);

alter table sobretasa_predio 
 add index ixfk_exencion_predio_exencion ();

alter table sobretasa_predio 
 add index ixfk_exencion_predio_pred01 (num_eac, rol);

alter table sobretasa_predio 
 add index ixfk_exencion_predio_simu01 (simulacion, num_eac);

alter table sobretasa_predio 
 add index ixfk_factor_predio_comuna ();

alter table sobretasa_predio 
 add index ixfk_factores_pre_area_ho01 (num_eac, simulacion);

alter table sobretasa_predio 
 add index ixfk_factores_pre_excepci01 (num_eac, simulacion);

alter table sobretasa_predio 
 add index ixfk_factores_pred_simula01 (simulacion, num_eac);

alter table sobretasa_predio 
 add index ixfk_factores_predio_ah_predio (rol);

alter table sobretasa_predio 
 add index ixfk_sobretasa_predio_pre01 (num_eac, rol);

alter table sobretasa_predio 
 add index ixfk_sobretasa_predio_sim01 (simulacion, num_eac);

alter table tasa_comuna 
 add index ixfk_tasa_comuna_comuna (cod_comuna);

alter table tasa_comuna 
 add index ixfk_tasa_comuna_simulacion (simulacion, num_eac);

alter table tasa_comuna 
 add index ixfk_valor_suelo_area_hom01 ();

alter table tasa_comuna 
 add index ixfk_valor_suelo_comuna (cod_comuna);

alter table tasa_comuna 
 add index ixfk_valor_suelo_simulacion ();

alter table tasa_comuna 
 add index ixfk_valor_terren_area_ho01 ();

alter table tasa_comuna 
 add index ixfk_valor_terren_area_ho02 ();

alter table tasa_comuna 
 add index ixfk_valor_terren_area_ho03 (num_eac, simulacion);

/* Create Foreign Key Constraints */

alter table area_homogenea 
 add constraint fk_area_homogenea_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table area_homogenea 
 add constraint fk_valor_constru_simulacion_01
	foreign key () references  () on delete no action on update no action;

alter table beneficio_adulto_mayor 
 add constraint fk_avaluo_predio_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table beneficio_adulto_mayor 
 add constraint fk_beneficio_adulto__comuna_01
	foreign key (cod_comuna) references comuna (cod_comuna) on delete no action on update no action;

alter table beneficio_adulto_mayor 
 add constraint fk_contribucion_avaluo_predio
	foreign key (num_eac, rol, simulacion) references  () on delete no action on update no action;

alter table beneficio_adulto_mayor 
 add constraint fk_reavaluo_predio_predio_eac
	foreign key (num_eac, rol) references  () on delete no action on update no action;

alter table calidad 
 add constraint fk_calidad_clase
	foreign key (cod_clase, num_eac, simulacion) references clase (cod_clase, num_eac, simulacion) on delete no action on update no action;

alter table calidad 
 add constraint fk_valor_constru_simulacion_01
	foreign key () references  () on delete no action on update no action;

alter table calidad_linea 
 add constraint fk_caso_excepcional_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table calidad_linea 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table calidad_linea 
 add constraint fk_factor_comercial_linea
	foreign key (num_linea, num_eac, rol) references  () on delete no action on update no action;

alter table calidad_linea 
 add constraint fk_factor_comercial_predio
	foreign key (rol) references  () on delete no action on update no action;

alter table calidad_linea 
 add constraint fk_factor_predio_comuna
	foreign key (cod_comuna) references  () on delete no action on update no action;

alter table calidad_linea 
 add constraint fk_factores_pre_area_homoge_01
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;

alter table calidad_linea 
 add constraint fk_factores_pre_excepcion_l_01
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;

alter table clase 
 add constraint fk_clase_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table clase 
 add constraint fk_valor_constru_simulacion_01
	foreign key () references  () on delete no action on update no action;

alter table comuna 
 add constraint fk_valor_constru_simulacion_01
	foreign key () references  () on delete no action on update no action;

alter table comuna_area_homogenea 
 add constraint fk_valor_suelo_comuna
	foreign key (cod_comuna) references comuna (cod_comuna) on delete no action on update no action;

alter table comuna_area_homogenea 
 add constraint fk_valor_terren_area_homoge_02
	foreign key (cod_ah, num_eac, simulacion) references area_homogenea (cod_ah, num_eac, simulacion) on delete no action on update no action;

alter table comuna_grupo_comunal 
 add constraint fk_comuna_grupo_comunal_comuna
	foreign key (cod_comuna) references comuna (cod_comuna) on delete no action on update no action;

alter table comuna_grupo_comunal 
 add constraint fk_comuna_grupo_grupo_comun_01
	foreign key (cod_grupo_comunal, num_eac, simulacion) references grupo_comunal (cod_grupo_comunal, num_eac, simulacion) on delete no action on update no action;

alter table condicion_linea_construccion 
 add constraint fk_comuna_grupo_comunal_comuna
	foreign key () references  () on delete no action on update no action;

alter table condicion_linea_construccion 
 add constraint fk_excepcion_linea_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table condicion_linea_construccion 
 add constraint fk_grupo_comunal_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table destino 
 add constraint fk_valor_constru_simulacion_01
	foreign key () references  () on delete no action on update no action;

alter table eac_base 
 add constraint fk_eac_base_simulacion_eac
	foreign key (num_eac) references eac (num_eac) on delete no action on update no action;

alter table eac_base 
 add constraint fk_eac_base_simulacion_eac02
	foreign key (num_eac_base) references eac (num_eac) on delete no action on update no action;

alter table exencion 
 add constraint fk_comuna_grupo_comunal_comuna
	foreign key () references  () on delete no action on update no action;

alter table exencion 
 add constraint fk_excepcion_linea_simulacion
	foreign key () references  () on delete no action on update no action;

alter table exencion 
 add constraint fk_grupo_comunal_simulacion
	foreign key () references  () on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_caso_excepcional_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_exencion_predio_exencion
	foreign key (cod_exencion) references exencion (cod_exencion) on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_exencion_predio_predio_eac
	foreign key (num_eac, rol) references predio_eac (num_eac, rol) on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_exencion_predio_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_factor_predio_comuna
	foreign key () references  () on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_factores_pre_area_homoge_01
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_factores_pre_excepcion_l_01
	foreign key (cod_exencion, num_eac, simulacion) references  () on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_factores_pred_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_factores_predio_ah_predio
	foreign key (rol) references  () on delete no action on update no action;

alter table factor_altura 
 add constraint fk_coef_altura_comuna_area__01
	foreign key (cod_comuna, cod_ah, num_eac, simulacion) references comuna_area_homogenea (cod_comuna, cod_ah, num_eac, simulacion) on delete no action on update no action;

alter table factor_altura 
 add constraint fk_coef_altura_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table factor_altura 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table factor_avaluo_global 
 add constraint fk_factor_avaluo_global_eac
	foreign key (num_eac_origen) references eac (num_eac) on delete no action on update no action;

alter table factor_avaluo_global 
 add constraint fk_factor_avaluo_simulacion_01
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table factor_comercial 
 add constraint fk_caso_excepcional_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table factor_comercial 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table factor_comercial 
 add constraint fk_factor_comercial_linea
	foreign key (num_linea, num_eac, rol) references linea (num_linea, num_eac, rol) on delete no action on update no action;

alter table factor_comercial 
 add constraint fk_factor_comercial_predio
	foreign key (rol) references predio (rol) on delete no action on update no action;

alter table factor_comercial 
 add constraint fk_factor_predio_comuna
	foreign key (cod_comuna) references  () on delete no action on update no action;

alter table factor_comercial 
 add constraint fk_factores_pre_area_homoge_01
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;

alter table factor_comercial 
 add constraint fk_factores_pre_excepcion_l_01
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;

alter table factor_frente_fondo 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table factor_predio_ah 
 add constraint fk_caso_excepcional_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table factor_predio_ah 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table factor_predio_ah 
 add constraint fk_factor_predio_comuna
	foreign key (cod_comuna) references comuna (cod_comuna) on delete no action on update no action;

alter table factor_predio_ah 
 add constraint fk_factores_pre_area_homoge_01
	foreign key (cod_ah, num_eac, simulacion) references area_homogenea (cod_ah, num_eac, simulacion) on delete no action on update no action;

alter table factor_predio_ah 
 add constraint fk_factores_pred_simulacion_01
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table factor_predio_ah 
 add constraint fk_factores_predio_ah_predio
	foreign key (rol) references predio (rol) on delete no action on update no action;

alter table factor_superficie 
 add constraint fk_coef_superfi_comuna_area_01
	foreign key (cod_comuna, cod_ah, num_eac, simulacion) references comuna_area_homogenea (cod_comuna, cod_ah,num_eac, simulacion) on delete no action on update no action;

alter table factor_superficie 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table grupo_comunal 
 add constraint fk_comuna_grupo_comunal_comuna
	foreign key () references  () on delete no action on update no action;

alter table grupo_comunal 
 add constraint fk_grupo_comunal_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table linea 
 add constraint fk_linea_predio_eac
	foreign key (num_eac, rol) references predio_eac (num_eac, rol) on delete no action on update no action;

alter table mapeo_clase_calidad 
 add constraint fk_mapeo_clase_calidad
	foreign key () references  () on delete no action on update no action;

alter table mapeo_clase_calidad 
 add constraint fk_mapeo_clase_calidad_eac
	foreign key (num_eac_origen) references eac (num_eac) on delete no action on update no action;

alter table participacion_bien_comun 
 add constraint fk_table1_predio_eac
	foreign key (num_eac, rol_bien_comun) references predio_eac (num_eac, rol) on delete no action on update no action;

alter table participacion_bien_comun 
 add constraint fk_table1_predio_eac02
	foreign key (num_eac, rol_predio) references predio_eac (num_eac, rol) on delete no action on update no action;

alter table piso_comuna 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table piso_comuna 
 add constraint fk_piso_comuna_comuna
	foreign key (cod_comuna) references comuna (cod_comuna) on delete no action on update no action;

alter table predio 
 add constraint fk_predio_comuna
	foreign key (cod_comuna) references comuna (cod_comuna) on delete no action on update no action;

alter table predio_compuesto 
 add constraint fk_predio_compuesto_predio_e02
	foreign key (num_eac, rol_parte) references predio_eac (num_eac, rol) on delete no action on update no action;

alter table predio_compuesto 
 add constraint fk_predio_compuesto_predio_eac
	foreign key (num_eac, rol_predio) references predio_eac (num_eac,rol) on delete no action on update no action;

alter table predio_compuesto 
 add constraint fk_table1_predio_eac
	foreign key (num_eac, rol_parte) references  () on delete no action on update no action;

alter table predio_compuesto 
 add constraint fk_table1_predio_eac02
	foreign key (num_eac, rol_predio) references  () on delete no action on update no action;

alter table predio_eac 
 add constraint fk_predio_eac_destino
	foreign key (cod_destino) references destino (cod_destino) on delete no action on update no action;

alter table predio_eac 
 add constraint fk_predio_eac_eac
	foreign key (num_eac) references eac (num_eac) on delete no action on update no action;

alter table predio_eac 
 add constraint fk_predio_eac_exencion
	foreign key (cod_exencion1) references exencion (cod_exencion) on delete no action on update no action;

alter table predio_eac 
 add constraint fk_predio_eac_exencion02
	foreign key (cod_exencion2) references exencion (cod_exencion) on delete no action on update no action;

alter table predio_eac 
 add constraint fk_predio_eac_predio
	foreign key (rol) references predio (rol) on delete no action on update no action;

alter table propiedad 
 add constraint fk_propiedad_predio
	foreign key (rol) references predio (rol) on delete no action on update no action;

alter table sim_contribucion 
 add constraint fk_avaluo_predio_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table sim_contribucion 
 add constraint fk_contribucion_avaluo_predio
	foreign key (num_eac, rol, simulacion) references sim_predio (num_eac, rol, simulacion) on delete no action on update no action;

alter table sim_contribucion 
 add constraint fk_reavaluo_predio_predio_eac
	foreign key (num_eac, rol) references  () on delete no action on update no action;

alter table sim_linea 
 add constraint fk_avaluo_linea_area_homogenea
	foreign key (cod_ah, num_eac, simulacion) references area_homogenea (cod_ah, num_eac, simulacion) on delete no action on update no action;

alter table sim_linea 
 add constraint fk_avaluo_linea_avaluo_predio
	foreign key (num_eac, simulacion, rol) references sim_predio (num_eac, rol, simulacion) on delete no action on update no action;

alter table sim_linea 
 add constraint fk_avaluo_linea_calidad
	foreign key (num_eac, calidad, simulacion, cod_clase) references calidad (calidad, num_eac, simulacion, cod_clase) on delete no action on update no action;

alter table sim_linea 
 add constraint fk_reavaluo_linea_linea
	foreign key (num_linea, num_eac, rol) references linea (num_linea, num_eac, rol) on delete no action on update no action;

alter table sim_linea 
 add constraint fk_sim_linea_condicion_espe_01
	foreign key (cod_condicion, num_eac, simulacion) references condicion_linea_construccion (cod_condicion, num_eac, simulacion) on delete no action on update no action;

alter table sim_participacion_bien_comun 
 add constraint fk_sim_participa_sim_predio_02
	foreign key (num_eac, simulacion, rol_predio) references sim_predio (num_eac, rol, simulacion) on delete no action on update no action;

alter table sim_participacion_bien_comun 
 add constraint fk_sim_participa_sim_predio_03
	foreign key (num_eac, simulacion, rol_bien_comun) references sim_predio (num_eac, rol, simulacion) on delete no action on update no action;

alter table sim_participacion_bien_comun 
 add constraint fk_table1_predio_eac
	foreign key (num_eac, rol_bien_comun) references  () on delete no action on update no action;

alter table sim_participacion_bien_comun 
 add constraint fk_table1_predio_eac02
	foreign key (num_eac, rol_predio) references  () on delete no action on update no action;

alter table sim_predio 
 add constraint fk_avaluo_predio_exencion
	foreign key (cod_exencion1) references exencion (cod_exencion) on delete no action on update no action;

alter table sim_predio 
 add constraint fk_avaluo_predio_exencion02
	foreign key (cod_exencion2) references exencion (cod_exencion) on delete no action on update no action;

alter table sim_predio 
 add constraint fk_avaluo_predio_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table sim_predio 
 add constraint fk_reavaluo_predio_predio_eac
	foreign key (num_eac, rol) references predio_eac (num_eac, rol) on delete no action on update no action;

alter table sim_predio 
 add constraint fk_sim_predio_destino
	foreign key (cod_destino) references destino (cod_destino) on delete no action on update no action;

alter table sim_predio_compuesto 
 add constraint fk_predio_compuesto_predio_e02
	foreign key (num_eac, rol_parte) references  () on delete no action on update no action;

alter table sim_predio_compuesto 
 add constraint fk_predio_compuesto_predio_eac
	foreign key (num_eac, rol_predio) references  () on delete no action on update no action;

alter table sim_predio_compuesto 
 add constraint fk_sim_predio_co_sim_predio_01
	foreign key (num_eac, simulacion, rol_predio) references sim_predio (num_eac, rol, simulacion) on delete no action on update no action;

alter table sim_predio_compuesto 
 add constraint fk_sim_predio_co_sim_predio_02
	foreign key (num_eac, simulacion, rol_parte) references sim_predio (num_eac, rol, simulacion) on delete no action on update no action;

alter table sim_predio_compuesto 
 add constraint fk_sim_predio_co_simulacion_01
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table sim_predio_compuesto 
 add constraint fk_table1_predio_eac
	foreign key (num_eac, rol_parte) references  () on delete no action on update no action;

alter table sim_predio_compuesto 
 add constraint fk_table1_predio_eac02
	foreign key (num_eac, rol_predio) references  () on delete no action on update no action;

alter table simulacion 
 add constraint fk_simulacion_eac
	foreign key (num_eac) references eac (num_eac) on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_caso_excepcional_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_correccion_fr_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_exencion_predio_exencion
	foreign key () references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_exencion_predio_predio_eac
	foreign key (num_eac, rol) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_exencion_predio_simulacion
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_factor_predio_comuna
	foreign key () references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_factores_pre_area_homoge_01
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_factores_pre_excepcion_l_01
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_factores_pred_simulacion_01
	foreign key (simulacion, num_eac) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_factores_predio_ah_predio
	foreign key (rol) references  () on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_sobretasa_predio_predio_eac
	foreign key (num_eac, rol) references predio_eac (num_eac, rol) on delete no action on update no action;

alter table sobretasa_predio 
 add constraint fk_sobretasa_predio_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table tasa_comuna 
 add constraint fk_tasa_comuna_comuna
	foreign key (cod_comuna) references comuna (cod_comuna) on delete no action on update no action;

alter table tasa_comuna 
 add constraint fk_tasa_comuna_simulacion
	foreign key (simulacion, num_eac) references simulacion (simulacion, num_eac) on delete no action on update no action;

alter table tasa_comuna 
 add constraint fk_valor_suelo_comuna
	foreign key (cod_comuna) references  () on delete no action on update no action;

alter table tasa_comuna 
 add constraint fk_valor_terren_area_homoge_02
	foreign key (num_eac, simulacion) references  () on delete no action on update no action;
