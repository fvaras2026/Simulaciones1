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

/*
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
*/

-- estructura de factores de distancia a camino
create table av30_param_suelo.factores_distancia_camino (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_fdcm_fdcm(id_ref) references av30_param_suelo.factores_distancia_camino(id),
    primary key (id)
);

-- estructura de factores de distancia a camino: factor por grupo de comunas, tipo camino, y tramo
create table av30_param_suelo.factor_distancia_camino (
    id_factores_distancia_camino mediumint not null,
    cod_grupo_comunas varchar(5),
    tipo_camino varchar(5) not null,
    distancia_desde decimal(6,2) not null,
    distancia_hasta decimal(6,2),
    porcentaje_rebaja decimal(5,2) not null,
    foreign key fk_fdca_fdcm(id_factores_distancia_camino) references av30_param_suelo.factores_distancia_camino(id),
    unique key (id_factores_distancia_camino, cod_grupo_comunas, tipo_camino, distancia_desde)
);

-- estructura de factores de distancia a camino: comuna y grupo asociado
create table av30_param_suelo.factor_distancia_camino_comuna (
    id_factores_distancia_camino mediumint not null,
    cod_comuna varchar(5) not null,
    cod_grupo_comunas varchar(5) not null,
    foreign key fk_fdcc_fdcm(id_factores_distancia_camino) references av30_param_suelo.factores_distancia_camino(id),
    primary key (id_factores_distancia_camino, cod_comuna)
);

-- estructura de valores de suelo
create table av30_param_suelo.valores_suelo (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    tipo_moneda_montos varchar(5), -- '$', 'UF', o algun otro, por ahora soportamos '$'
    moneda_montos decimal(5,0),    -- semestre moneda, en caso que tipo moneda sea '$'
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    primary key (id)
);

-- valores de suelo asociados a comuna, sector y clase
create table av30_param_suelo.valor_suelo (
    id_valores_suelo mediumint not null,
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor decimal(20,4) not null,
    foreign key fk_vscl_vasu(id_valores_suelo) references av30_param_suelo.valores_suelo(id),
    primary key (id_valores_suelo, cod_comuna, sector, clase)
);

