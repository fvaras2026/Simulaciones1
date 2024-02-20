use av30_param_construccion;

-- drop tables

drop table if exists av30_param_construccion.clase_construccion cascade;
drop table if exists av30_param_construccion.factor_comercial cascade;
drop table if exists av30_param_construccion.factores_comercial cascade;
drop table if exists av30_param_construccion.factor_construccion_comuna cascade;
drop table if exists av30_param_construccion.factor_construccion_comuna_en_grupo cascade;
drop table if exists av30_param_construccion.factores_construccion_comuna cascade;
drop table if exists av30_param_construccion.factor_depreciacion cascade;
drop table if exists av30_param_construccion.factores_depreciacion cascade;
drop table if exists av30_param_construccion.valor_construccion cascade;
drop table if exists av30_param_construccion.valores_construccion cascade;

-- create tables

-- TODO: esta table deberia pasar a la estructura de parametros,
--       puede cambiar en el tiempo, hacer refactoring cuando se requiera
create table av30_param_construccion.clase_construccion (
    cod_clase varchar(5) not null,
    descripcion varchar(100) not null,
    primary key (cod_clase)
);

-- estructura de factores comerciales
create table av30_param_construccion.factores_comercial (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    primary key (id)
);

create table av30_param_construccion.factor_comercial_predio (
    id_factores_comercial mediumint not null,
    rol varchar(15) not null,
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),
    foreign key fk_fcpr_fcom(id_factores_comercial) references av30_param_construccion.factores_comercial(id),
    primary key(id_factores_comercial, rol)
);

create table av30_param_construccion.factor_comercial_linea (
    id_factores_comercial mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),
    foreign key fk_fcli_fcom(id_factores_comercial) references av30_param_construccion.factores_comercial(id),
    primary key(id_factores_comercial, rol, num_linea)
);

-- estructura de factores de construccion asociados a grupos de comunas
create table av30_param_construccion.factores_construccion_comuna (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    primary key (id)
);

-- estructura de factores de construccion asociados a grupos de comunas: factor por grupo
create table av30_param_construccion.factor_construccion_comuna (
    id_factores_construccion_comuna mediumint not null,
    cod_grupo_comunas varchar(5) not null,
    factor decimal(5,2) not null,
    foreign key fk_fcgc_fcco(id_factores_construccion_comuna) references av30_param_construccion.factores_construccion_comuna(id),
    primary key (id_factores_construccion_comuna, cod_grupo_comunas)
);

-- estructura de factores de construccion asociados a grupos de comunas: comunas en grupos
create table av30_param_construccion.factor_construccion_comuna_en_grupo (
    id_factores_construccion_comuna mediumint not null,
    cod_comuna varchar(5) not null,
    cod_grupo_comunas varchar(5) not null,
    foreign key fk_fccg_fcco(id_factores_construccion_comuna) references av30_param_construccion.factores_construccion_comuna(id),
    primary key (id_factores_construccion_comuna, cod_comuna)
);

-- estructura de factores de depreciacion
create table av30_param_construccion.factores_depreciacion (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_fdps_fdps(id_ref) references av30_param_construccion.factores_depreciacion(id),
    primary key (id)
);

-- estructura de factores de depreciacion: factor por clase de construccion
create table av30_param_construccion.factor_depreciacion (
    id_factores_depreciacion mediumint not null,
    cod_clase varchar(5) not null,
    depreciacion decimal(8,4) not null,
    max_depreciacion decimal(8,4) not null,
    foreign key fk_fdep_fdps(id_factores_depreciacion) references av30_param_construccion.factores_depreciacion(id),
    primary key (id_factores_depreciacion, cod_clase)
);

-- estructura de valores de construccion asociados a clase y calidad
create table av30_param_construccion.valores_construccion (
    id mediumint not null auto_increment,
    eac varchar(10) not null,
    tipo_moneda_montos varchar(5), -- '$', 'UF', o algun otro, por ahora soportamos '$'
    moneda_montos decimal(5,0),    -- semestre moneda, en caso que tipo moneda sea '$'
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    primary key (id)
);

-- estructura de valores de construccion asociados a clase y calidad: valores por clase y calidad
create table av30_param_construccion.valor_construccion (
    id_valores_construccion mediumint not null,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor decimal(20,4) not null,
    foreign key fk_vcca_vaco(id_valores_construccion) references av30_param_construccion.valores_construccion(id),
    primary key (id_valores_construccion, cod_clase, calidad)
);

/*
create table av30_param_construccion.calidad_linea (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),
    calidad decimal(2,0) not null,

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_proceso, _cod_comuna, _manzana, _rol, _num_linea)
);

alter table av30_param_construccion.calidad_linea add index idx_calin_lin(id_proceso, rol, num_linea);

-- factor asociado a clase de construccion
create table av30_param_construccion.factor_clase_construccion (
    id_proceso mediumint not null default -1,
    cod_clase varchar(5),
    nombre varchar(100),
    factor decimal(5,2),
    primary key (id_proceso, codigo)
);

create table av30_param_construccion.factor_comercial (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_proceso, _cod_comuna, _manzana, _rol, _num_linea)
);

alter table av30_param_construccion.factor_comercial add index idx_fcomrc_lin(id_proceso, rol, num_linea);

create table av30_param_construccion.grupo_comunas (
    id_proceso mediumint not null default -1,
    cod_grupo_comunas varchar(5) not null,
    factor decimal(5,2) not null,
    primary key (id_proceso, cod_grupo_comunas)
);

create table av30_param_construccion.cambio_clase_calidad (
    eac_origen varchar(10) not null,
    cod_clase_origen varchar(5) not null,
    calidad_origen decimal(2,0) not null,
    id_proceso mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    primary key (eac_origen, cod_clase_origen, calidad_origen, id_proceso)
);

alter table av30_param_construccion.cambio_clase_calidad add index idx_cmclca_sim(id_proceso);

create table av30_param_construccion.piso_comuna (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    piso decimal(3,0) not null,
    primary key (id_proceso, cod_comuna)
);

create table av30_param_construccion.calidad (
    id_proceso mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor_uf decimal(10,4),
    valor_pesos decimal(20,0),
    descripcion varchar(100),
    primary key (id_proceso, cod_clase, calidad)
);
*/

/*
-- create foreign keys

alter table calidad
 add constraint fk_calpcl
    foreign key (id_proceso, cod_clase) 
    references clase (id_proceso, cod_clase) 
    on delete cascade on update no action;

alter table calidad_linea 
 add constraint fk_calcmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete cascade on update no action;

alter table calidad_linea 
 add constraint fk_calsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table clase 
 add constraint fk_clasim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table comuna_grupo_comunas
 add constraint fk_cgccmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table comuna_grupo_comunas
 add constraint fk_cgcgcm
    foreign key (id_proceso, cod_grupo_comunal) 
    references grupo_comunal (id_proceso, cod_grupo_comunal) 
    on delete cascade on update no action;

alter table factor_comercial 
 add constraint fk_fcmcmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete cascade on update no action;

alter table factor_comercial 
 add constraint fk_fcmsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table grupo_comunas
 add constraint fk_gcosim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table cambio_clase_calidad 
 add constraint fk_mcceac
    foreign key (eac_origen) 
    references eac (eac) 
    on delete no action on update no action;

alter table piso_comuna 
 add constraint fk_piccmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table piso_comuna 
 add constraint fk_picsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;
*/