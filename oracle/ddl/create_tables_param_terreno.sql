create table avl_param_terreno.coef_superficie (
    id_param integer not null,
    cod_comuna varchar2(5) not null,
    area_homogenea varchar2(6) not null,
    superficie_desde number(9) not null,
    superficie_hasta number(9),
    coeficiente number(5,2) not null,
    constraint csup_pk primary key (id_param, cod_comuna, area_homogenea, superficie_desde),
    constraint csup_pcmp foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);
