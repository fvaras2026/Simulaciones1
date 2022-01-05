-- carga tablas stg_bien_comun, stg_linea, stg_predio

source sql/load/load_bienes_comunes.sql;
source sql/load/load_lineas.sql;
source sql/load/load_predios.sql;

-- lo que sigue es previo a insert_catastro():

alter table calidad_linea drop foreign key fk_calpre;
alter table exencion_predio drop foreign key fk_exppre;
alter table linea drop foreign key fk_linpea;
alter table predio_compuesto drop foreign key fk_pcopre_parte;
-- alter table predio_compuesto drop foreign key fk_pcopre_predio;
alter table predio_eac drop foreign key fk_peapre;
alter table propiedad drop foreign key fk_propre;

truncate table linea;
truncate table participacion_bien_comun;
truncate table predio_compuesto;
truncate table propiedad;
truncate table predio;
truncate table predio_eac;

alter table calidad_linea 
 add constraint fk_calpre
    foreign key (rol) 
    references predio (rol) 
    on delete cascade on update no action;

alter table exencion_predio 
 add constraint fk_exppre
    foreign key (rol) 
    references predio (rol) 
    on delete cascade on update no action;

alter table linea 
 add constraint fk_linpea
    foreign key (eac, rol) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

alter table predio_compuesto 
 add constraint fk_pcopre_parte
    foreign key (eac, rol_parte) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;

/*
alter table predio_compuesto 
 add constraint fk_pcopre_predio
    foreign key (eac, rol_predio) 
    references predio_eac (eac, rol) 
    on delete cascade on update no action;
*/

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
