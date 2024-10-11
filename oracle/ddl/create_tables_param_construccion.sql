create table avl_param_construccion.clase_construccion (
    codigo varchar2(5) not null,
    descripcion varchar2(100) not null,
    constraint ccns_pk primary key (codigo)
);

create table avl_param_construccion.coef_depreciacion (
    id_param integer default -1 not null,
    cod_clase varchar2(5) not null,
    depreciacion number(8,4) not null,
    max_depreciacion number(8,4) not null,
    constraint cdep_pk primary key (id_param, cod_clase),
    constraint cdep_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);
