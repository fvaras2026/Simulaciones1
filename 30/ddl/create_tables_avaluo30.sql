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
