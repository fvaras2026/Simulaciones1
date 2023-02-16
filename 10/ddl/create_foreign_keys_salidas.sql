alter table sim_contribucion 
 add constraint fk_cntspr
    foreign key (id_simulacion, rol) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;

/* se elimina esta fk para poder realizar la carga (hay inconsistencias)
alter table sim_linea 
 add constraint fk_sliaho
    foreign key (id_simulacion, cod_comuna, cod_ah) 
    references area_homogenea (id_simulacion, cod_comuna, cod_ah) 
    on delete cascade on update no action;
*/

/* se elimina para no forzar la carga, en simulaciones de informatica
alter table sim_linea 
 add constraint fk_slicac
    foreign key (id_simulacion, cod_clase_catastro, calidad_catastro) 
    references calidad (id_simulacion, cod_clase, calidad) 
    on delete cascade on update no action;

alter table sim_linea 
 add constraint fk_slicam
    foreign key (id_simulacion, cod_clase_mapeo, calidad_mapeo) 
    references calidad (id_simulacion, cod_clase, calidad) 
    on delete cascade on update no action;
*/

/* se elimina mientras no hay consistencia
alter table sim_linea 
 add constraint fk_sliclc
    foreign key (cod_condicion) 
    references condicion_linea_construccion (cod_condicion) 
    on delete no action on update no action;
*/

alter table sim_linea 
 add constraint fk_slides
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table sim_linea 
 add constraint fk_slispr
    foreign key (id_simulacion, rol) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;

/* se elimina esta fk para poder realizar la carga (hay inconsistencias)
alter table sim_participacion_bien_comun 
 add constraint fk_spbspr_biencomun
    foreign key (id_simulacion, rol_bien_comun) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;

alter table sim_participacion_bien_comun 
 add constraint fk_spbspr_predio
    foreign key (id_simulacion, rol_predio) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;
*/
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
    foreign key (id_simulacion) 
    references simulacion (id) 
    on delete cascade on update no action;

/* se elimina esta fk soportar simulaciones de informatica,
   que no parten de las tablas predio y predio_eac
alter table sim_predio 
 add constraint fk_sprpre
    foreign key (rol) 
    references predio (rol) 
    on delete cascade on update no action;
*/

/* se elimina esta fk para poder realizar la carga (hay inconsistencias)
alter table sim_predio_compuesto 
 add constraint fk_spcspr_parte
    foreign key (id_simulacion, rol_parte) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;

alter table sim_predio_compuesto 
 add constraint fk_spcspr_predio
    foreign key (id_simulacion, rol_predio) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;
*/
