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
