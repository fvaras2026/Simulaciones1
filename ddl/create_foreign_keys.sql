alter table area_homogenea 
 add constraint fk_ahosim 
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table beneficio_adulto_mayor 
 add constraint fk_bamsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table beneficio_adulto_mayor 
 add constraint fk_bampea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table calidad 
 add constraint fk_calcla
    foreign key (eac, simulacion, cod_clase) 
    references clase (eac, simulacion, cod_clase) 
    on delete cascade on update no action;

alter table calidad_linea 
 add constraint fk_calpea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table calidad_linea 
 add constraint fk_calsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table clase 
 add constraint fk_clasim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table comuna_grupo_comunal 
 add constraint fk_cgccmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table comuna_grupo_comunal 
 add constraint fk_cgcgcm
    foreign key (eac, simulacion, cod_grupo_comunal) 
    references grupo_comunal (eac, simulacion, cod_grupo_comunal) 
    on delete cascade on update no action;

/*
alter table condicion_linea_construccion 
 add constraint fk_clcsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;
*/

alter table eac_base 
 add constraint fk_ebaeac_eac
    foreign key (eac) 
    references eac (eac) 
    on delete no action on update no action;

alter table eac_base 
 add constraint fk_ebaeac_eacbase
    foreign key (eac_base) 
    references eac (eac) 
    on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_expexn
    foreign key (cod_exencion) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_exppea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table exencion_predio 
 add constraint fk_expsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table factor_altura 
 add constraint fk_falaho
    foreign key (eac, simulacion, cod_comuna, cod_ah) 
    references area_homogenea (eac, simulacion, cod_comuna, cod_ah) 
    on delete cascade on update no action;

alter table factor_altura 
 add constraint fk_falcmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table factor_avaluo_global 
 add constraint fk_fageac
    foreign key (eac_origen) 
    references eac (eac) 
    on delete no action on update no action;

alter table factor_avaluo_global 
 add constraint fk_fagsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table factor_comercial 
 add constraint fk_fcmpea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table factor_comercial 
 add constraint fk_fcmsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table factor_frente_fondo 
 add constraint fk_fffsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table factor_predio_ah 
 add constraint fk_fpaaho
    foreign key (eac, simulacion, cod_comuna, cod_ah) 
    references area_homogenea (eac, simulacion, cod_comuna, cod_ah) 
    on delete cascade on update no action;

alter table factor_predio_ah 
 add constraint fk_fpapea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table factor_predio_ah 
 add constraint fk_fpasim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table factor_superficie 
 add constraint fk_fsuaho
    foreign key (eac, simulacion, cod_comuna, cod_ah) 
    references area_homogenea (eac, simulacion, cod_comuna, cod_ah) 
    on delete cascade on update no action;

alter table factor_superficie 
 add constraint fk_fsucmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table factor_superficie 
 add constraint fk_fsusim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table grupo_comunal 
 add constraint fk_gcosim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table linea 
 add constraint fk_linpea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table mapeo_clase_calidad 
 add constraint fk_mcceac
    foreign key (eac_origen) 
    references eac (eac) 
    on delete no action on update no action;

alter table mapeo_clase_calidad 
 add constraint fk_mcccal
    foreign key (eac, simulacion, cod_clase, calidad) 
    references calidad (eac, simulacion, cod_clase, calidad) 
    on delete cascade on update no action;

alter table participacion_bien_comun 
 add constraint fk_pcbpea_biencomun
    foreign key (eac, rol_bien_comun) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table participacion_bien_comun 
 add constraint fk_pbcpea_predio
    foreign key (eac, rol_predio) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table piso_comuna 
 add constraint fk_piccmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table piso_comuna 
 add constraint fk_picsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table predio 
 add constraint fk_precmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table predio_compuesto 
 add constraint fk_pcopre_parte
    foreign key (eac, rol_parte) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table predio_compuesto 
 add constraint fk_pcopre_predio
    foreign key (eac, rol_predio) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table predio_eac 
 add constraint fk_predes
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table predio_eac 
 add constraint fk_peaexn_exencion1
    foreign key (cod_exencion1) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table predio_eac 
 add constraint fk_peaexn_exencion2
    foreign key (cod_exencion2) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table predio_eac 
 add constraint fk_peapre
    foreign key (rol) 
    references predio (rol) 
    on delete cascade on update no action;

alter table propiedad 
 add constraint fk_propre
    foreign key (rol) 
    references predio (rol) 
    on delete cascade on update no action;

alter table sim_contribucion 
 add constraint fk_cntspr
    foreign key (eac, simulacion, rol) 
    references sim_predio (eac, simulacion, rol) 
    on delete cascade on update no action;

alter table sim_linea 
 add constraint fk_sliaho
    foreign key (eac, simulacion, cod_comuna, cod_ah) 
    references area_homogenea (eac, simulacion, cod_comuna, cod_ah) 
    on delete cascade on update no action;

alter table sim_linea 
 add constraint fk_slicac
    foreign key (eac, simulacion, cod_clase_catastro, calidad_catastro) 
    references calidad (eac, simulacion, cod_clase, calidad) 
    on delete cascade on update no action;

alter table sim_linea 
 add constraint fk_slicam
    foreign key (eac, simulacion, cod_clase_mapeo, calidad_mapeo) 
    references calidad (eac, simulacion, cod_clase, calidad) 
    on delete cascade on update no action;

alter table sim_linea 
 add constraint fk_sliclc
    foreign key (/* eac, simulacion, */ cod_condicion) 
    references condicion_linea_construccion (/* eac, simulacion, */ cod_condicion) 
    on delete no action on update no action;

alter table sim_linea 
 add constraint fk_slilin
    foreign key (eac, rol, num_linea) 
    references linea (eac, rol, num_linea) 
    on delete cascade on update no action;

alter table sim_linea 
 add constraint fk_slispr
    foreign key (eac, simulacion, rol) 
    references sim_predio (eac, simulacion, rol) 
    on delete cascade on update no action;

alter table sim_participacion_bien_comun 
 add constraint fk_spbspr_biencomun
    foreign key (eac, simulacion, rol_bien_comun) 
    references sim_predio (eac, simulacion, rol) 
    on delete cascade on update no action;

alter table sim_participacion_bien_comun 
 add constraint fk_spbspr_predio
    foreign key (eac, simulacion, rol_predio) 
    references sim_predio (eac, simulacion, rol) 
    on delete cascade on update no action;

alter table sim_predio 
 add constraint fk_sprdes
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table sim_predio 
 add constraint fk_sprexn_exencion1
    foreign key (cod_exencion1) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table sim_predio 
 add constraint fk_sprexn_exencion2
    foreign key (cod_exencion2) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table sim_predio 
 add constraint fk_sprsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table sim_predio 
 add constraint fk_sprpea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table sim_predio_compuesto 
 add constraint fk_spcspr_parte
    foreign key (eac, simulacion, rol_parte) 
    references sim_predio (eac, simulacion, rol) 
    on delete cascade on update no action;

alter table sim_predio_compuesto 
 add constraint fk_spcspr_predio
    foreign key (eac, simulacion, rol_predio) 
    references sim_predio (eac, simulacion, rol) 
    on delete cascade on update no action;

alter table simulacion 
 add constraint fk_simeac
    foreign key (eac) references eac (eac) 
    on delete cascade on update no action;

alter table sobretasa_predio 
 add constraint fk_stppea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table sobretasa_predio 
 add constraint fk_stpsim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;

alter table tasa_comuna 
 add constraint fk_tcocmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table tasa_comuna 
 add constraint fk_tcosim
    foreign key (eac, simulacion) 
    references simulacion (eac, simulacion) 
    on delete cascade on update no action;
