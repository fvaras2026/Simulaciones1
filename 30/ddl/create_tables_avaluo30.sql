/* drop tables */

/*
drop table if exists avaluo30.comuna_proceso cascade;
drop table if exists avaluo30.eac_operacion cascade;
drop table if exists avaluo30.rol_proceso cascade;
*/

/* create tables */

create table avaluo30.comuna_proceso
(
    cod_comuna varchar(5) not null,
    procesar int,
    primary key (cod_comuna)
);

create table avaluo30.eac_operacion
(
    eac varchar(5) not null,
    primary key (eac)
);

create table avaluo30.rol_proceso
(
    rol varchar(15) not null,
    procesar int,
    primary key (rol)
);

-- estudio coeficiente de pisos, equipo Giovanni

-- datos agregados por comuna, requeridos por Issis
create table avaluo30.variacion_comuna (
    simulacion int,
    cod_comuna varchar(5) not null,
    avaluo_vigente decimal(20) not null,
    avaluo_simulacion decimal(20) not null,
    cuota1_vigente decimal(20) not null,
    cuota1_simulacion decimal(20) not null,
    primary key (simulacion, cod_comuna)
);

create table avaluo30.ah_valor_altura(
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    descripcion varchar(100),
    piso_desde int,
    piso_hasta int,
    factor decimal(10,3),
    num_predios_bc int,
    num_predios_otros int,
    primary key (cod_comuna, cod_ah)
);

create table avaluo30.error_log (
    id int auto_increment primary key,
    err_time timestamp default current_timestamp,
    err_code int,
    err_msg text
);

create table avaluo30.avaluo_alges (
    rol varchar(15) not null,
    avaluo_simple decimal(25,10),
    avaluo_pp decimal(25,10),
    avaluo_sii decimal(25),
    valor_muestra_uf decimal(25,10),
    valor_peso decimal(25,10),
    primary key (rol)
);

create table avaluo30.linea_construccion_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,

    -- avaluo
    avaluo_alges decimal(20,0),
    avaluo_sii decimal(20,0),
    tipo varchar(1) as (case when avaluo_alges is not null then 'A' else 'S' end),
    avaluo_sii_usado decimal(20,0) as (case when avaluo_alges is null then avaluo_sii else 0 end),
    avaluo decimal(20,0) as (coalesce(avaluo_alges, avaluo_sii)),

    primary key (id_proceso, rol, num_linea)
);

create table avaluo30.predio_construccion_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,

    -- avaluo
    num_lineas_alges int,
    num_lineas_sii int,
    avaluo_alges decimal(20,0) not null,
    avaluo_sii decimal(20,0) not null,
    avaluo_alges_bc decimal(20,0) not null,
    avaluo_sii_bc decimal(20,0) not null,
    avaluo decimal(20,0) as (avaluo_alges + avaluo_sii),
    avaluo_bc decimal(20,0) as (avaluo_alges_bc + avaluo_sii_bc),

    primary key (id_proceso, rol)
);
