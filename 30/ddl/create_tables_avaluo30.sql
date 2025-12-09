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
