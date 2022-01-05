alter table sim_contribucion drop foreign key fk_cntspr;
alter table sim_linea drop foreign key fk_slispr;

truncate table sim_contribucion;
truncate table sim_contribuciones2;
truncate table sim_linea;
truncate table sim_participacion_bien_comun;
truncate table sim_predio_compuesto;
truncate table sim_predio;

truncate table sim_linea_comp;
truncate table sim_predio_comp;

truncate table sal_linea;
truncate table sal_predio;

truncate table sim_res_comuna_ah;
truncate table sim_res_comuna_ah_destino;
truncate table sim_res_comuna_ah_ubicacion;

alter table sim_contribucion 
 add constraint fk_cntspr
    foreign key (id_simulacion, rol) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;

alter table sim_linea 
 add constraint fk_slispr
    foreign key (id_simulacion, rol) 
    references sim_predio (id_simulacion, rol) 
    on delete cascade on update no action;
