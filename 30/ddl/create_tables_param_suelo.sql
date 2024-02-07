use av30_param_suelo;

-- drop tables

drop table if exists av30_param_suelo.comuna_grupo_comunas cascade;
drop table if exists av30_param_suelo.rebaja_camino cascade;
drop table if exists av30_param_suelo.tipo_camino cascade;
drop table if exists av30_param_suelo.tipo_camino_map cascade;
drop table if exists av30_param_suelo.valor_suelo cascade;

-- create tables

create table av30_param_suelo.tipo_camino (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    nombre2 varchar(100) not null,
    primary key (codigo)
);

create table av30_param_suelo.tipo_camino_map (
    codigo1 varchar(5) not null,
    codigo2 varchar(5) not null,
    primary key (codigo1)
);

create table av30_param_suelo.clase_suelo (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    primary key (codigo)
);

create table av30_param_suelo.comuna_grupo_comunas (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_grupo_comunas varchar(5) not null,
    primary key (id_proceso, cod_comuna)
);

create table av30_param_suelo.rebaja_camino (
    id_proceso mediumint not null default -1,
    cod_grupo_comunas varchar(5),
    tipo_camino varchar(5) not null,
    distancia_desde decimal(6,2) not null,
    distancia_hasta decimal(6,2),
    porcentaje_deduccion decimal(5,2) not null,
    unique key (id_proceso, cod_grupo_comunas, tipo_camino, distancia_desde)
);

create table av30_param_suelo.valor_suelo (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor decimal(15,0) not null,
    primary key (id_proceso, cod_comuna, sector, clase)
);
