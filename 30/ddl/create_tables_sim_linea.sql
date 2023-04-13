use av30_simulacion;

-- drop tables

drop table if exists av30_simulacion.linea_avaluo cascade;
drop table if exists av30_simulacion.linea_construccion cascade;
drop table if exists av30_simulacion.linea_terreno cascade;
drop table if exists av30_simulacion.linea_factor cascade;
drop table if exists av30_simulacion.linea cascade;

-- create tables

create table linea (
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

alter table linea
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    -- add tipo_suelo decimal(1,0) as (case when tipo = 'SL' then 1 else 0 end),
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end)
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

create table linea_factor (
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

create table linea_suelo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,

    -- factores suelo
    factor_rebaja_camino decimal(5,2),

    valor_unitario decimal(10,2) not null,

    primary key (id_proceso, rol, num_linea)
);

create table linea_terreno (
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

    valor_unitario decimal(10,2) not null,

    primary key (id_proceso, rol, num_linea)
);

create table linea_construccion (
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

    valor_unitario decimal(10,2) not null,

    primary key (id_proceso, rol, num_linea)
);

create table linea_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,

    -- avaluo
    valor_unitario decimal(10,0) not null,
    avaluo_calc decimal(20,0) not null, -- valor_unitario * superficie * factores
    factor_actualizacion decimal(7,6),
    avaluo_ajustado decimal(20,0) as (round(avaluo_calc * coalesce(factor_actualizacion, 1))),
    avaluo_ext decimal(20,0),
    avaluo decimal(20,0) as (coalesce(avaluo_ext, avaluo_ajustado)),
    
    -- pruebas
    valor_unitario2 decimal(10,0) as (valor_unitario * factor_actualizacion),
    avaluo2 decimal(20,0) as (valor_unitario2 * superficie),
    avaluo3 decimal(20,0) as (valor_unitario * superficie * factor_actualizacion),

    primary key (id_proceso, rol, tipo, num_linea)
);

alter table linea_avaluo
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    -- add tipo_suelo decimal(1,0) as (case when tipo = 'SL' then 1 else 0 end);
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
