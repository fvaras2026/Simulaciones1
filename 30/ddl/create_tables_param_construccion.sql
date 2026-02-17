use av30_param_construccion;

-- drop tables
/*
drop table if exists av30_param_construccion.clase_construccion cascade;
drop table if exists av30_param_construccion.factor_comercial cascade;
drop table if exists av30_param_construccion.factores_comercial cascade;
drop table if exists av30_param_construccion.factor_construccion cascade;
drop table if exists av30_param_construccion.factor_construccion_grupo_comunas cascade;
drop table if exists av30_param_construccion.factor_depreciacion cascade;
drop table if exists av30_param_construccion.valor_construccion cascade;
*/

-- create tables

-- TODO: esta table deberia pasar a la estructura de parametros,
--       puede cambiar en el tiempo, hacer refactoring cuando se requiera
create table av30_param_construccion.clase_construccion (
    cod_clase varchar(5) not null,
    descripcion varchar(100) not null,
    primary key (cod_clase)
);

-- param compuesto, nombre = 'factor_comercial'
create table av30_param_construccion.factor_comercial_predio (
    id_param mediumint not null,
    rol varchar(15) not null,
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),
    foreign key fk_fcpr_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key(id_param, rol)
);

-- param compuesto, nombre = 'factor_comercial'
create table av30_param_construccion.factor_comercial_linea (
    id_param mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),
    foreign key fk_fcli_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key(id_param, rol, num_linea)
);

-- estructura de factores de construccion asociados a grupos de comunas: factor por grupo
-- param compuesto, nombre = 'factor_construccion'
create table av30_param_construccion.factor_construccion (
    id_param mediumint not null,
    cod_grupo_comunas varchar(5) not null,
    factor decimal(5,2) not null,
    foreign key fk_fccm_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_grupo_comunas)
);

-- estructura de factores de construccion asociados a grupos de comunas: comunas en grupos
-- param compuesto, nombre = 'factor_construccion'
create table av30_param_construccion.factor_construccion_grupo_comunas (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_grupo_comunas varchar(5) not null,
    foreign key fk_fcgc_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna)
);

-- estructura de factores de depreciacion: factor por clase de construccion
create table av30_param_construccion.factor_depreciacion (
    id_param mediumint not null,
    cod_clase varchar(5) not null,
    depreciacion decimal(8,4) not null,
    max_depreciacion decimal(8,4) not null,
    foreign key fk_fdep_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_clase)
);

-- estructura de factores de pisos (coef de construccion en altura, CCA)
create table av30_param_construccion.factor_construccion_altura (
    id_param mediumint not null,
    cod_clase varchar(5),
    calidad decimal(2,0),
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    foreign key fk_fcca_prmc(id_param) references av30_proceso.param_compuesto(id)
);

alter table av30_param_construccion.factor_construccion_altura add index idx_fcca_pk(id_param, cod_clase, calidad, piso_desde);

create table av30_param_construccion.sin_coef_altura (
    id_param mediumint not null,
    rol varchar(15) not null,
    foreign key fk_sca_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- estructura de valores de construccion asociados a clase y calidad: valores por clase y calidad
create table av30_param_construccion.valor_construccion (
    id_param mediumint not null,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor decimal(20,4) not null,
    foreign key fk_vaco_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_clase, calidad)
);

-- ML (ALGES)

create table av30_param_construccion.clase_construccion_ml (
    cod_clase varchar(5) not null,
    cod_clase_ml varchar(2) not null,
    primary key (cod_clase)
);

create table av30_param_construccion.destino_ml (
    cod_destino varchar(5) not null,
    cod_destino_ml varchar(2) not null,
    primary key (cod_destino)
);

create table av30_param_construccion.zona_ml (
    cod_direccion_regional varchar(5) not null,
    cod_comuna varchar(5) not null,
    cod_zona_ml varchar(2) not null,
    primary key (cod_direccion_regional, cod_comuna)
);

create table av30_param_construccion.coef_construccion_ml (
    id_param mediumint not null,
    clase varchar(5) not null,
    -- coeficientes para calculo de probabilidad de pertenencia a clase
    cls_calidad decimal(20,15) not null,
    cls_calidad_dummy decimal(20,15) not null,
    cls_dest_bodega_habitacional decimal(20,15) not null,
    cls_dest_comercio decimal(20,15) not null,
    cls_dest_equipamiento decimal(20,15) not null,
    cls_dest_estacionamiento decimal(20,15) not null,
    cls_dest_habitacional decimal(20,15) not null,
    cls_dest_oficina decimal(20,15) not null,
    cls_dest_otros decimal(20,15) not null,
    cls_dest_productivo decimal(20,15) not null,
    cls_zona_austral decimal(20,15) not null,
    cls_zona_centro decimal(20,15) not null,
    cls_zona_norte decimal(20,15) not null,
    cls_zona_sur decimal(20,15) not null,
    cls_cons_0_1979 decimal(20,15) not null,
    cls_cons_1980_1999 decimal(20,15) not null,
    cls_cons_2000_2009 decimal(20,15) not null,
    cls_cons_2010_ decimal(20,15) not null,
    cls_num_pisos decimal(20,15) not null,
    cls_unidades_en_bc decimal(20,15) not null,
    -- coeficientes de avaluo
    avl_intercepto decimal(20,15) not null,
    avl_calidad decimal(20,15) not null,
    avl_mtrl_acero decimal(20,15) not null,
    avl_mtrl_adobe decimal(20,15) not null,
    avl_mtrl_albanileria decimal(20,15) not null,
    avl_mtrl_hormigon decimal(20,15) not null,
    avl_mtrl_madera decimal(20,15) not null,
    avl_mtrl_prefabricado decimal(20,15) not null,
    avl_num_pisos decimal(20,15) not null,
    avl_unidades_en_bc decimal(20,15) not null,
    primary key (id_param, clase)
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