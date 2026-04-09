use av30_param_terreno;

-- drop tables
/*
drop table if exists av30_param_terreno.datos_terreno_linea cascade;
drop table if exists av30_param_terreno.datos_terreno_predio cascade;
drop table if exists av30_param_terreno.factor_altura cascade;
drop table if exists av30_param_terreno.factor_superficie cascade;
drop table if exists av30_param_terreno.frente cascade;
*/

-- create tables

/*
create table av30_param_terreno.datos_linea (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15), -- rol actual (no cnp)
    num_linea decimal(4,0),

    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_proceso, _cod_comuna, _manzana, _rol, _num_linea)
);

alter table av30_param_terreno.datos_linea add index idx_datlit_man(id_proceso, _cod_comuna, _manzana);

alter table av30_param_terreno.datos_linea add index idx_datlit_rol(id_proceso, rol);
alter table av30_param_terreno.datos_linea add index idx_datlit_sim(id_proceso);
alter table av30_param_terreno.datos_linea add index idx_datlit_aho(id_proceso, cod_comuna, cod_ah);
*/

-- estructura de datos de terreno predios, detalle
create table av30_param_terreno.datos_terreno_predio (
    id_param mediumint not null,
    rol varchar(15) not null,
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    foreign key fk_dtpr_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- estructura de datos de terreno lineas, detalle
create table av30_param_terreno.datos_terreno_linea (
    id_param mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0),
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    foreign key fk_dtli_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol, num_linea)
);

/*
-- se alimenta de archivo BRSNECOEF
create table av30_param_terreno.factor_ah (
    id_proceso mediumint not null default -1,
    cod_ah varchar(6) not null,
    factor decimal(5,2) not null,
    primary key (id_proceso, cod_ah)
);
*/

-- estructura de factor altura
create table av30_param_terreno.factor_altura (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    foreign key fk_falt_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah, piso_desde)
);

create table av30_param_terreno.factor_frente_fondo (
    id_param mediumint not null,
    cuociente_desde decimal(8,3) not null,
    cuociente_hasta decimal(8,3),
    factor decimal(5,2) not null,
    foreign key fk_ffrf_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cuociente_desde)
);

-- estructura de factor superficie
create table av30_param_terreno.factor_superficie (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_desde decimal(12) not null,
    superficie_hasta decimal(12),
    factor decimal(8,2) not null,
    foreign key fk_fsup_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah, superficie_desde)
);

create table av30_param_terreno.factor_superficie_generico (
    id_param mediumint not null,
    desde decimal(12) not null,
    hasta decimal(12),
    factor decimal(8,2) not null,
    foreign key fk_fsug_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, desde)
);

create table av30_param_terreno.factor_superficie_funcion (
    id_param mediumint not null,
    cod_destino varchar(5) not null,
    base decimal(5,3) not null,
    exponente decimal(15,10) not null,
    foreign key fk_fsuf_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_destino)
);

create table av30_param_terreno.frente (
    id_param mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    frente decimal(8,2) not null,
    foreign key fk_frnt_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- estructura de valores de terreno, por comuna y area homogenea
create table av30_param_terreno.valor_terreno (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_minima decimal(12),
    superficie_maxima decimal(12),
    valor decimal(20,4) not null,
    foreign key fk_vate_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah)
);

alter table av30_param_terreno.valor_terreno add index idx_vte_idp(id_param);

create table av30_param_terreno.ah_cartografia (
    rol varchar(15),
    ah_mantenedor varchar(6),
    ah_cartografia varchar(6)
);

alter table av30_param_terreno.ah_cartografia add index idx_ahca(rol);

/* por ahora parece no estar usandose...
-- TODO: simplificar: cod_ubicacion debe estar en area_homogenea,
--       y esta tabla debe tener prefijo stg_
create table ubicacion_ah (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    cod_ubicacion varchar(5),
    primary key (id_proceso, cod_comuna, cod_ah)
);
*/

-- create foreign keys

/*
alter table area_homogenea 
 add constraint fk_ahocmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete cascade on update no action;

alter table area_homogenea 
 add constraint fk_ahosim 
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table factor_altura 
 add constraint fk_falcmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table factor_altura 
 add constraint fk_falsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete no action on update no action;

alter table factor_frente_fondo 
 add constraint fk_fffsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table factor_superficie 
 add constraint fk_fsucmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table factor_superficie 
 add constraint fk_fsusim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;
*/