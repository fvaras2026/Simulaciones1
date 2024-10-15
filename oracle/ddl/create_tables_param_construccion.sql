create table avl_param_construccion.clase_construccion (
    codigo varchar2(5) not null,
    descripcion varchar2(100) not null,
    constraint ccns_pk primary key (codigo)
);

grant select on avl_param_construccion.clase_construccion to avl_calculo;

create table avl_param_construccion.coef_depreciacion (
    id_param integer default -1 not null,
    cod_clase varchar2(5) not null,
    depreciacion number(8,4) not null,
    max_depreciacion number(8,4) not null,
    constraint cdep_pk primary key (id_param, cod_clase),
    constraint cdep_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param_construccion.coef_depreciacion to avl_calculo;

create table avl_param_construccion.condicion_especial (
    codigo varchar2(5) not null,
    nombre varchar2(50),
    coeficiente number(4,2) not null,
    constraint coco_pk primary key (codigo)
);

grant select on avl_param_construccion.condicion_especial to avl_calculo;

-- estructura de factores de construccion asociados a grupos de comunas: factor por grupo
-- param compuesto, nombre = 'factor_construccion'
create table avl_param_construccion.factor_construccion (
    id_param integer default -1 not null,
    cod_grupo_comunas varchar2(5) not null,
    factor number(5,2) not null,
    constraint fcns_pk primary key (id_param, cod_grupo_comunas),
    constraint fcns_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param_construccion.factor_construccion to avl_calculo;

-- estructura de factores de construccion asociados a grupos de comunas: comunas en grupos
-- param compuesto, nombre = 'factor_construccion'
create table avl_param_construccion.factor_construccion_grupo_comunas (
    id_param integer default -1 not null,
    cod_comuna varchar2(5) not null,
    cod_grupo_comunas varchar2(5) not null,
    constraint fcgc_pk primary key (id_param, cod_comuna),
    constraint fcgc_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param_construccion.factor_construccion_grupo_comunas to avl_calculo;

create table avl_param_construccion.valor_construccion (
    id_param integer default -1 not null,
    cod_clase varchar2(5) not null,
    calidad number(2) not null,
    valor number(20,4) not null,
    constraint vaco_pk primary key (id_param, cod_clase, calidad),
    constraint vaco_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

create index avl_param_construccion.idx_vaco_pcmp on avl_param_construccion.valor_construccion(id_param);

grant select on avl_param_construccion.valor_construccion to avl_calculo;