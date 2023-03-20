use av30_param_suelo;

-- drop tables

drop table if exists av30_param_suelo.comuna_grupo_comunas cascade;
drop table if exists av30_param_suelo.rebaja_camino cascade;
drop table if exists av30_param_suelo.valor_suelo cascade;

-- create tables

create table comuna_grupo_comunas (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_grupo_comunas varchar(5) not null,
    primary key (id_proceso, cod_comuna)
);

create table rebaja_camino (
    id_proceso mediumint not null default -1,
    cod_grupo_comunas varchar(5),
    tipo_camino varchar(5) not null,
    distancia_desde decimal(6,2) not null,
    distancia_hasta decimal(6,2),
    porcentaje_deduccion decimal(5,2) not null,
    unique key (id_proceso, cod_grupo_comunas, tipo_camino, distancia_desde)
);

create table valor_suelo (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor decimal(15,0) not null,
    primary key (id_proceso, cod_comuna, sector, clase)
);
