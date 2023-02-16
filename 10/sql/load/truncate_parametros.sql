alter table mapeo_clase_calidad drop foreign key fk_mcccal;
alter table mapeo_clase_calidad drop foreign key fk_mcccor;

-- truncate table factor_frente_fondo;
truncate table area_homogenea;
truncate table brsimsobretasa;
truncate table brtmpnosne;
truncate table calidad;
truncate table comuna_grupo_comunal;
truncate table datos_linea_terreno;
truncate table dfl2;
truncate table factor_ah;
truncate table factor_altura;
truncate table factor_comercial;
truncate table factor_superficie;
truncate table piso_comuna;
truncate table ubicacion_ah;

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
