create table avl_param_terreno.coef_altura (
    id_param integer default -1 not null,
    cod_comuna varchar2(5) not null,
    area_homogenea varchar2(6) not null,
    piso_desde number(3) not null,
    piso_hasta number(3),
    coeficiente number(5,2) not null,
    constraint calt_pk primary key (id_param, cod_comuna, area_homogenea, piso_desde),
    constraint calt_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param_terreno.coef_altura to avl_calculo;

create table avl_param_terreno.coef_superficie (
    id_param integer default -1 not null,
    cod_comuna varchar2(5) not null,
    area_homogenea varchar2(6) not null,
    superficie_desde number(12) not null,
    superficie_hasta number(12),
    coeficiente number(5,2) not null,
    constraint csup_pk primary key (id_param, cod_comuna, area_homogenea, superficie_desde),
    constraint csup_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param_terreno.coef_superficie to avl_calculo;
grant select, insert on avl_param_terreno.coef_superficie to avl_param;

-- estructura de datos de terreno predios, detalle
create table avl_param_terreno.datos_terreno_predio (
    id_param integer default -1 not null,
    rol_cnp varchar2(15) not null,
    area_homogenea varchar2(6),
    cod_caso_excepcional varchar2(5),
    coef_caso_excepcional__ number(4,2),
    coef_guia_terreno number(4,2),
    coef_caso_excepcional as (case when to_number(cod_caso_excepcional) = 0 
                                    and coef_caso_excepcional__ = 0 
                                   then 1 
                                   else coef_caso_excepcional__ 
                              end),
    constraint dtpr_pk primary key (id_param, rol_cnp),
    constraint dtpr_pcmp foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param_terreno.datos_terreno_predio to avl_calculo;
grant insert on avl_param_terreno.datos_terreno_predio to avl_param;

-- estructura de datos de terreno lineas, detalle
create table avl_param_terreno.datos_terreno_linea (
    id_param integer default -1 not null,
    rol_cnp varchar2(15) not null,
    linea number(4,0),
    area_homogenea varchar2(6),
    cod_caso_excepcional varchar2(5),
    coef_caso_excepcional__ number(4,2),
    coef_guia_terreno number(4,2),
    coef_caso_excepcional as (case when to_number(cod_caso_excepcional) = 0 
                                    and coef_caso_excepcional__ = 0 
                                   then 1 
                                   else coef_caso_excepcional__ 
                              end),
    constraint dtli_pk primary key (id_param, rol_cnp, linea),
    constraint dtli_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param_terreno.datos_terreno_linea to avl_calculo;
grant select, insert on avl_param_terreno.datos_terreno_linea to avl_param;

create table avl_param_terreno.valor_terreno (
    id_param integer default -1 not null,
    cod_comuna varchar2(5) not null,
    area_homogenea varchar2(6) not null,
    valor number(20,4) not null,
    constraint vate_pk primary key (id_param, cod_comuna, area_homogenea),
    constraint vate_pcmp_fk foreign key (id_param) 
        references avl_param.param_compuesto(id) on delete cascade
);

create index avl_param_terreno.idx_vate_pcmp on avl_param_terreno.valor_terreno(id_param);

grant select on avl_param_terreno.valor_terreno to avl_calculo;
grant select, insert on avl_param_terreno.valor_terreno to avl_param;
