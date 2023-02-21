use avaluo30;

-- drop tables

drop table if exists avaluo30.beneficio_adulto_mayor cascade;
drop table if exists avaluo30.comuna_grupo_comunal cascade;
drop table if exists avaluo30.con_sobretasa cascade;
drop table if exists avaluo30.sin_sobretasa cascade;
drop table if exists avaluo30.datos_linea_terreno cascade;
drop table if exists avaluo30.dfl2 cascade;
drop table if exists avaluo30.eac_base cascade;
drop table if exists avaluo30.exencion_predio cascade;
drop table if exists avaluo30.factor_ah cascade;
drop table if exists avaluo30.factor_altura cascade;
drop table if exists avaluo30.factor_comercial cascade;
drop table if exists avaluo30.factor_frente_fondo cascade;
drop table if exists avaluo30.factor_superficie cascade;
drop table if exists avaluo30.grupo_comunal cascade;
drop table if exists avaluo30.mapeo_clase_calidad cascade;
drop table if exists avaluo30.calidad_linea cascade;
drop table if exists avaluo30.calidad_pesos cascade;
drop table if exists avaluo30.calidad_uf cascade;
drop table if exists avaluo30.clase cascade;
drop table if exists avaluo30.piso_comuna cascade;
drop table if exists avaluo30.tasa_comuna cascade;
drop table if exists avaluo30.ubicacion_ah cascade;
drop table if exists avaluo30.area_homogenea cascade;

-- create tables

create table area_homogenea (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    nombre_ah varchar(100) not null,
    factor decimal(8,2) not null,
    superficie_maxima decimal(12,2) not null,
    valor_pesos decimal(15,4),
    valor_uf decimal(15,4),
    primary key (id_proceso, cod_comuna, cod_ah)
);

create table beneficio_adulto_mayor (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table calidad_pesos (
    id_proceso mediumint not null default -1,
    eac varchar(5),
    semestre decimal(5,0), -- ano-semestre
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor_pesos decimal(20,0) not null,
    descripcion varchar(100),
    primary key (id_proceso, eac, semestre, cod_clase, calidad)
);

create table calidad_uf (
    id_proceso mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor_uf decimal(10,4) not null,
    descripcion varchar(100),
    primary key (id_proceso, cod_clase, calidad)
);

create table calidad_linea (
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

alter table calidad_linea add index idx_callin_lin(id_proceso, rol, num_linea);

create table clase (
    id_proceso mediumint not null default -1,
    cod_clase varchar(5) not null,
    tipo varchar(1) not null check (tipo in ('C','S')) comment 'C (construccion), S (suelo)',
    depreciacion decimal(8,4) not null,
    max_depreciacion decimal(8,4) not null,
    descripcion varchar(100) not null,
    primary key (id_proceso, cod_clase)
);

alter table clase add index idx_clase_sim(id_proceso);

create table comuna_grupo_comunal (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_grupo_comunal varchar(5) not null,
    primary key (id_proceso, cod_comuna, cod_grupo_comunal)
);

create table datos_linea_terreno (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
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

alter table datos_linea_terreno add index idx_dalite_man(id_proceso, _cod_comuna, _manzana);

alter table datos_linea_terreno add index idx_dalite_rol(id_proceso, rol);
alter table datos_linea_terreno add index idx_dalite_sim(id_proceso);
alter table datos_linea_terreno add index idx_dalite_aho(id_proceso, cod_comuna, cod_ah);

-- se alimenta de archivo BRTMPREBDFL2
create table dfl2 (
    id_proceso mediumint not null default -1,
    rol varchar(15),
    fraccion_dfl2 decimal(5,4), -- TODO: revisar, tal vez deberia ser not null
    primary key (id_proceso, rol)
);

create table eac_base (
    id_proceso mediumint not null default -1,
    eac_base varchar(10) not null,
    factor_avaluo_global decimal(9,6) not null,
    procesar int not null default 1,
    primary key (id_proceso, eac_base)
);

create table exencion_predio (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    cod_exencion varchar(5) not null,
    factor_exencion decimal(4,2) not null,
    primary key (id_proceso, rol, cod_exencion)
);

-- se alimenta de archivo BRSNECOEF
create table factor_ah (
    id_proceso mediumint not null default -1,
    cod_ah varchar(6) not null,
    factor decimal(5,2) not null,
    primary key (id_proceso, cod_ah)
);

create table factor_altura (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    primary key (id_proceso, cod_comuna, cod_ah, piso_desde)
);

create table factor_comercial (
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

alter table factor_comercial add index idx_fcomer_lin(id_proceso, rol, num_linea);

create table factor_frente_fondo (
    id_proceso mediumint not null default -1,
    inicio_cuo decimal(8,3) not null,
    fin_cuo decimal(8,3),
    factor decimal(5,2) not null,
    primary key (id_proceso, inicio_cuo)
);

create table factor_superficie (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_desde decimal(9) not null,
    superficie_hasta decimal(9),
    factor decimal(5,2) not null,
    primary key (id_proceso, cod_comuna, cod_ah, superficie_desde)
);

create table frente (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    frente decimal(8,2) not null,
    primary key (id_proceso, rol)
);

create table grupo_comunal (
    id_proceso mediumint not null default -1,
    cod_grupo_comunal varchar(5) not null,
    factor decimal(5,2) not null,
    primary key (id_proceso, cod_grupo_comunal)
);

create table mapeo_clase_calidad (
    eac_origen varchar(10) not null,
    cod_clase_origen varchar(5) not null,
    calidad_origen decimal(2,0) not null,
    id_proceso mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    primary key (eac_origen, cod_clase_origen, calidad_origen, id_proceso)
);

alter table mapeo_clase_calidad add index idx_mpclca_sim(id_proceso);

create table piso_comuna (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    piso decimal(3,0) not null,
    primary key (id_proceso, cod_comuna)
);

-- sitios no edificados
create table sne (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_proceso, rol)
);

-- predios exentos de sobretasa
create table sin_sobretasa (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_proceso, rol)
);

create table tasa_comuna (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    tasa decimal(5,3) not null,
    primary key (id_proceso, cod_comuna)
);

create table ubicacion (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    cod_ubicacion varchar(5) not null,
    primary key (id_proceso, rol)
);

-- TODO: simplificar: cod_ubicacion debe estar en area_homogenea,
--       y esta tabla debe tener prefijo stg_
create table ubicacion_ah (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    cod_ubicacion varchar(5),
    primary key (id_proceso, cod_comuna, cod_ah)
);

-- create foreign keys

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

alter table beneficio_adulto_mayor 
 add constraint fk_bamsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table calidad_pesos
 add constraint fk_calpcl
    foreign key (id_proceso, cod_clase) 
    references clase (id_proceso, cod_clase) 
    on delete cascade on update no action;

alter table calidad_uf
 add constraint fk_calucl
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

alter table comuna_grupo_comunal 
 add constraint fk_cgccmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table comuna_grupo_comunal 
 add constraint fk_cgcgcm
    foreign key (id_proceso, cod_grupo_comunal) 
    references grupo_comunal (id_proceso, cod_grupo_comunal) 
    on delete cascade on update no action;

alter table exencion_predio 
 add constraint fk_expexn
    foreign key (cod_exencion) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table exencion_predio 
 add constraint fk_expsim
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

alter table grupo_comunal 
 add constraint fk_gcosim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;

alter table mapeo_clase_calidad 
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
