use avaluo20;

alter table area_homogenea 
 add constraint fk_ahocmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete cascade on update no action;

alter table area_homogenea 
 add constraint fk_ahosim 
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table beneficio_adulto_mayor 
 add constraint fk_bamsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table calidad 
 add constraint fk_calcla
    foreign key (id_simulacion, cod_clase) 
    references clase (id_simulacion, cod_clase) 
    on delete cascade on update no action;

alter table calidad_linea 
 add constraint fk_calcmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete cascade on update no action;

alter table calidad_linea 
 add constraint fk_calsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table clase 
 add constraint fk_clasim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table comuna_grupo_comunal 
 add constraint fk_cgccmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table comuna_grupo_comunal 
 add constraint fk_cgcgcm
    foreign key (id_simulacion, cod_grupo_comunal) 
    references grupo_comunal (id_simulacion, cod_grupo_comunal) 
    on delete cascade on update no action;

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
 add constraint fk_expsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table factor_altura 
 add constraint fk_falcmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table factor_altura 
 add constraint fk_falsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete no action on update no action;

alter table factor_avaluo_global 
 add constraint fk_fageac
    foreign key (eac_origen) 
    references eac (eac) 
    on delete no action on update no action;

alter table factor_avaluo_global 
 add constraint fk_fagsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table factor_comercial 
 add constraint fk_fcmcmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete cascade on update no action;

alter table factor_comercial 
 add constraint fk_fcmsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table factor_frente_fondo 
 add constraint fk_fffsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table factor_predio_ah 
 add constraint fk_fpaaho
    foreign key (id_simulacion, cod_comuna, cod_ah) 
    references area_homogenea (id_simulacion, cod_comuna, cod_ah) 
    on delete cascade on update no action;

alter table factor_predio_ah 
 add constraint fk_fpacmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete cascade on update no action;

alter table factor_predio_ah 
 add constraint fk_fpasim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table factor_superficie 
 add constraint fk_fsucmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table factor_superficie 
 add constraint fk_fsusim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table grupo_comunal 
 add constraint fk_gcosim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table linea 
 add constraint fk_lindes
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table linea 
 add constraint fk_linpre
    foreign key (id_simulacion, rol) 
    references predio (id_simulacion, rol) 
    on delete cascade on update no action;

alter table mapeo_clase_calidad 
 add constraint fk_mccsim
    foreign key (id_simulacion_origen) 
    references simulacion (id) 
    on delete no action on update no action;

alter table mapeo_clase_calidad 
 add constraint fk_mcccal
    foreign key (id_simulacion, cod_clase, calidad) 
    references calidad (id_simulacion, cod_clase, calidad) 
    on delete cascade on update no action;

alter table mapeo_clase_calidad 
 add constraint fk_mcccor
    foreign key (id_simulacion_origen, cod_clase_origen, calidad_origen) 
    references calidad (id_simulacion, cod_clase, calidad) 
    on delete cascade on update no action;

alter table participacion_bien_comun 
 add constraint fk_pcbcmn_biencomun
    foreign key (id_simulacion, rol_bien_comun) 
    references predio (id_simulacion, rol) 
    on delete cascade on update no action;

alter table participacion_bien_comun 
 add constraint fk_pcbcmn_predio
    foreign key (id_simulacion, rol_predio) 
    references predio (id_simulacion, rol) 
    on delete cascade on update no action;

alter table piso_comuna 
 add constraint fk_piccmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table piso_comuna 
 add constraint fk_picsim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

alter table predio 
 add constraint fk_precmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table predio
 add constraint fk_predes
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table predio
 add constraint fk_preeac
    foreign key (eac_base) 
    references eac (eac) 
    on delete no action on update no action;

alter table predio
 add constraint fk_peaexn_exencion1
    foreign key (cod_exencion1) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table predio
 add constraint fk_peaexn_exencion2
    foreign key (cod_exencion2) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table simulacion 
 add constraint fk_simeac
    foreign key (eac) references eac (eac) 
    on delete cascade on update no action;

alter table tasa_comuna 
 add constraint fk_tcocmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table tasa_comuna 
 add constraint fk_tcosim
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;
