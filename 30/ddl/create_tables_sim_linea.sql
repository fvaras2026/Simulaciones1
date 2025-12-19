-- drop tables
/*
drop table if exists av30_simulacion.linea_avaluo cascade;
drop table if exists av30_simulacion.linea_construccion cascade;
drop table if exists av30_simulacion.linea_terreno cascade;
drop table if exists av30_simulacion.linea_factor cascade;
drop table if exists av30_simulacion.linea cascade;
*/

-- create tables

create table avaluo30.linea_tasaciones (
    dr varchar(100),
    cod_comuna_actual varchar(5),
    comuna_actual varchar(100),
    manzana varchar(5),
    num_predio varchar(5),
    rol varchar(15),
    tipo_predio varchar(5),
    cod_ah varchar(6),
    piso_maximo int,
    tipo_linea varchar(5),
    num_linea int,
    avaluo int,
    primary key (tol, tipo_linea, num_linea)
);

create table av30_simulacion.linea (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    
    -- se toma desde tabla frente (frente.csv)
    frente decimal(8,2),

    -- se toma desde datos_linea_terreno (BRSIMDOSLINEAS.txt, BRSIMPLAPRED.txt)
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(5,2),

    -- se toma desde factor_altura (BRSIMALTURA.txt)
    factor_altura decimal(5,2),

    -- se toma desde factor_comercial (BRSIMCFCCOM.txt)
    factor_guia_comercial decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    -- se toma desde comuna_grupo_comunal, grupo_comunal (...)
    factor_comuna decimal(5,2),
    -- se toma desde condicion_construccion (...)
    factor_condicion decimal(5,2),

    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    -- add tipo_suelo decimal(1,0) as (case when tipo = 'SL' then 1 else 0 end),
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno)
    ;

-- factores lineas terreno:
--    ALTRA(5,2): altura
--    CORTE(5,2): corrector terreno
--    FREFO(5,2): frente fondo
--    SUPER(5,2): superficie

-- factores lineas construccion:
--    CMUNA(5,2): comuna
--    CONDI(5,2): condicion
--    CORCM(6,2): corrector comercial
--    DEPRE(6,3): depreciacion
--    GUICM(6,2): guia comercial
--    OTROS(6,2): otros

create table av30_simulacion.linea_factor (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    cod_factor varchar(5) not null,
    factor_calc decimal(6,3),
    factor_ext decimal(6,3),
    factor decimal(6,3) as (coalesce(factor_ext, factor_calc)),
    primary key (id_proceso, rol, tipo, num_linea, cod_factor)
);

create table av30_simulacion.linea_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,

    -- factores terreno
    factor_altura decimal(5,2),
    factor_ah decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    factor_rebaja_camino decimal(5,2),

    valor_unitario decimal(20,4) not null,

    primary key (id_proceso, rol, num_linea)
);

create table av30_simulacion.linea_construccion (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,

    -- factores construccion
    factor_comuna decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    factor_pisos decimal(6,2),

    valor_unitario decimal(20,4) not null,

    primary key (id_proceso, rol, num_linea)
);

-- version de avaluo de construccion basado en machine learning
create table av30_simulacion.linea_construccion_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4) not null,
    -- variables para calculo de probabilidad de pertenencia a clase
    calidad decimal(2) not null,
    calidad_dummy decimal(1) not null,
    dest_bodega_habitacional decimal(1) not null,
    dest_comercio decimal(1) not null,
    dest_equipamiento decimal(1) not null,
    dest_estacionamiento decimal(1) not null,
    dest_habitacional decimal(1) not null,
    dest_oficina decimal(1) not null,
    dest_otros decimal(1) not null,
    dest_productivo decimal(1) not null,
    zona_austral decimal(1) not null,
    zona_centro decimal(1) not null,
    zona_norte decimal(1) not null,
    zona_sur decimal(1) not null,
    cons_0_1979 decimal(1) not null,
    cons_1980_1999 decimal(1) not null,
    cons_2000_2009 decimal(1) not null,
    cons_2010_ decimal(1) not null,
    num_pisos decimal(4) not null,
    unidades_en_bc decimal(4) not null,
    -- variables para calculo de avaluo
    mtrl_acero decimal(1) not null,
    mtrl_adobe decimal(1) not null,
    mtrl_albanileria decimal(1) not null,
    mtrl_hormigon decimal(1) not null,
    mtrl_madera decimal(1) not null,
    mtrl_prefabricado decimal(1) not null,
    primary key (id_proceso, rol, num_linea)
);

-- version de avaluo de construccion basado en machine learning
create table av30_simulacion.linea_construccion_calc_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4) not null,
    clase varchar(5) not null,
    result_cls decimal(20,6) not null,
    result_avl decimal(20,6) not null,
    primary key (id_proceso, rol, num_linea, clase)
);

-- version de avaluo de construccion basado en machine learning
create table av30_simulacion.linea_construccion_valor_unitario_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4) not null,
    prb_clase1 decimal(20,19) not null,
    prb_clase2 decimal(20,19) not null,
    avl_clase1 decimal(20,6) not null,
    avl_clase2 decimal(20,6) not null,
    valor_unitario decimal(20,6) not null,
    primary key (id_proceso, rol, num_linea)
);

create table av30_simulacion.linea_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,

    -- avaluo
    valor_unitario decimal(10,0) not null,
    factor_actualizacion decimal(7,6),
    avaluo decimal(20,0) not null,

    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea_avaluo
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno);

create table av30_simulacion.linea_avaluo_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,

    -- avaluo
    valor_unitario decimal(10,0) not null,
    factor_actualizacion decimal(7,6),
    avaluo decimal(20,0) not null,

    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea_avaluo_ml
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno);

-- create foreign keys

/*
alter table linea 
 add constraint fk_lindes
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table linea 
 add constraint fk_lindep
    foreign key (cod_destino_predio) 
    references destino (cod_destino) 
    on delete no action on update no action;
*/

-- TODO: agregar FKs hacia tabla proceso
-- TODO: agregar FKs en linea, etc.
