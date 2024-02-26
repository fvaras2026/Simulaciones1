use av30_param_terreno;

-- drop tables
/*
-- drop table if exists av30_param_terreno.area_homogenea cascade;
drop table if exists av30_param_terreno.datos_terreno_linea cascade;
drop table if exists av30_param_terreno.datos_terreno_lineas cascade;
drop table if exists av30_param_terreno.datos_terreno_predio cascade;
drop table if exists av30_param_terreno.datos_terreno_predios cascade;
-- drop table if exists av30_param_terreno.factor_ah cascade;
drop table if exists av30_param_terreno.factor_altura cascade;
drop table if exists av30_param_terreno.factores_altura cascade;
-- drop table if exists av30_param_terreno.factor_frente_fondo cascade;
drop table if exists av30_param_terreno.factor_superficie cascade;
drop table if exists av30_param_terreno.factores_superficie cascade;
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

-- estructura de datos de terreno predios
create table av30_param_terreno.datos_terreno_predios (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_dtps_dtps(id_ref) references av30_param_terreno.datos_terreno_predios(id),
    primary key (id)
);

-- estructura de datos de terreno predios, detalle
create table av30_param_terreno.datos_terreno_predio (
    id_terreno_predios mediumint not null,
    rol varchar(15) not null,
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    foreign key fk_dtpr_dtps(id_terreno_predios) references av30_param_terreno.datos_terreno_predios(id),
    primary key (id_terreno_predios, rol)
);

-- estructura de datos de terreno lineas
create table av30_param_terreno.datos_terreno_lineas (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_dtls_dtls(id_ref) references av30_param_terreno.datos_terreno_lineas(id),
    primary key (id)
);

-- estructura de datos de terreno lineas, detalle
create table av30_param_terreno.datos_terreno_linea (
    id_terreno_lineas mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0),
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    foreign key fk_dtln_dtls(id_terreno_lineas) references av30_param_terreno.datos_terreno_lineas(id),
    primary key (id_terreno_lineas, rol, num_linea)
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
create table av30_param_terreno.factores_altura (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_fsal_fsal(id_ref) references av30_param_terreno.factores_altura(id),
    primary key (id)
);

-- estructura de factor altura, detalle
create table av30_param_terreno.factor_altura (
    id_factores_altura mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    foreign key fk_falt_fsal(id_factores_altura) references av30_param_terreno.factores_altura(id),
    primary key (id_factores_altura, cod_comuna, cod_ah, piso_desde)
);

/*
create table av30_param_terreno.factor_frente_fondo (
    id_proceso mediumint not null default -1,
    cuociente_desde decimal(8,3) not null,
    cuociente_hasta decimal(8,3),
    factor decimal(5,2) not null,
    primary key (id_proceso, cuociente_desde)
);

create table av30_param_terreno.factor_superficie (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_desde decimal(9) not null,
    superficie_hasta decimal(9),
    factor decimal(5,2) not null,
    primary key (id_proceso, cod_comuna, cod_ah, superficie_desde)
);
*/

-- estructura de factor superficie
create table av30_param_terreno.factores_superficie (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_fssu_fssu(id_ref) references av30_param_terreno.factores_superficie(id),
    primary key (id)
);

-- estructura de factor superficie, detalle
create table av30_param_terreno.factor_superficie (
    id_factores_superficie mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_desde decimal(9) not null,
    superficie_hasta decimal(9),
    factor decimal(5,2) not null,
    foreign key fk_fsup_fssu(id_factores_superficie) references av30_param_terreno.factores_superficie(id),
    primary key (id_factores_superficie, cod_comuna, cod_ah, superficie_desde)
);

/*
create table av30_param_terreno.frente (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    frente decimal(8,2) not null,
    primary key (id_proceso, rol)
);
*/
create table av30_param_terreno.frente (
    id_param mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    frente decimal(8,2) not null,
    foreign key fk_frnt_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- estructura de valores de terreno asociados a comuna y area homogenea
create table av30_param_terreno.valores_terreno (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    tipo_moneda_montos varchar(5), -- '$', 'UF', o algun otro, por ahora soportamos '$'
    moneda_montos decimal(5,0),    -- semestre moneda, en caso que tipo moneda sea '$'
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    primary key (id)
);

-- estructura de valores de terreno asociados a comuna y area homogenea: valores por comuna y area homogenea
create table av30_param_terreno.valor_terreno (
    id_valores_terreno mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    valor decimal(20,4) not null,
    foreign key fk_vaho_vate(id_valores_terreno) references av30_param_terreno.valores_terreno(id),
    primary key (id_valores_terreno, cod_comuna, cod_ah)
);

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