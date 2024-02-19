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

/*
create table av30_param_suelo.valor_suelo (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor decimal(15,0) not null,
    primary key (id_proceso, cod_comuna, sector, clase)
);
*/

-- estructura de valores de suelo asociados a comuna, sector y clase
create table av30_param_suelo.valores_suelo (
    id mediumint not null auto_increment,
    eac varchar(10) not null,
    tipo_moneda_montos varchar(5), -- '$', 'UF', o algun otro, por ahora soportamos '$'
    moneda_montos decimal(5,0),    -- semestre moneda, en caso que tipo moneda sea '$'
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    primary key (id)
);

-- estructura de valores de terreno asociados a comuna, sector y clase: valores por comuna, sector y clase
create table av30_param_suelo.valor_sector_clase (
    id_valores_suelo mediumint not null,
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor decimal(20,4) not null,
    foreign key fk_vscl_vasu(id_valores_suelo) references av30_param_suelo.valores_suelo(id),
    primary key (id_valores_suelo, cod_comuna, sector, clase)
);

