use avaluo20;

/* drop tables */

drop table if exists caso_excepcional cascade;
drop table if exists comuna cascade;
drop table if exists condicion_linea_construccion cascade;
drop table if exists destino cascade;
drop table if exists direccion_regional cascade;
drop table if exists exencion cascade;
drop table if exists log cascade;

/* create tables */

create table caso_excepcional
(
    cod_excepcion varchar(5) not null,
    descripcion varchar(500) not null,
    factor decimal(4,2) not null,
    primary key (cod_excepcion)
);

create table comuna
(
    cod_comuna varchar(5) not null,
    nombre_comuna varchar(100) not null,
    cod_direccion_regional varchar(5) not null,
    primary key (cod_comuna)
);

create table condicion_linea_construccion
(
    cod_condicion varchar(5) not null,
    descripcion varchar(50),
    factor decimal(4,2) not null,
    primary key (cod_condicion)
);

create table destino
(
    cod_destino varchar(5) not null,
    descripcion varchar(100) not null,
    primary key (cod_destino)
);

create table direccion_regional
(
    cod_direccion_regional varchar(5) not null,
    nombre_direccion_regional varchar(100) not null,
    orden decimal(2),
    primary key (cod_direccion_regional)
);

create table exencion
(
    cod_exencion varchar(5) not null,
    descripcion varchar(50) null,
    factor decimal(4,2) not null,
    exencion_dfl2 decimal(1,0) not null, 
    primary key (cod_exencion)
);

create table log
(
    id mediumint not null auto_increment,
    id_simulacion mediumint,
    fecha timestamp(6) not null default current_timestamp(6),
    texto varchar(1000),
    primary key (id)
);
