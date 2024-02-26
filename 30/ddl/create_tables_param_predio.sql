use av30_param_predio;

-- drop tables
/*
drop table if exists av30_param_predio.dfl2_predio cascade;
drop table if exists av30_param_predio.dfl2 cascade;
drop table if exists av30_param_predio.exencion_predio cascade;
drop table if exists av30_param_predio.sne_predio cascade;
drop table if exists av30_param_predio.sne cascade;
drop table if exists av30_param_predio.ubicacion_predio cascade;
drop table if exists av30_param_predio.ubicacion cascade;
*/

-- create tables

-- se alimenta de archivo BRTMPREBDFL2
create table av30_param_predio.dfl2 (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_dfl2_dfl2(id_ref) references av30_param_predio.dfl2(id),
    primary key(id)
);

create table av30_param_predio.dfl2_predio (
    id mediumint not null,
    rol varchar(15) not null,
    fraccion_dfl2 decimal(5,4), -- TODO: revisar, tal vez deberia ser not null
    foreign key fk_dflp_dfl2(id) references av30_param_predio.dfl2(id),
    primary key (id, rol)
);

/*
-- sitios no edificados
create table av30_param_predio.sne (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    ubicacion varchar(1),
    cambio_ubicacion varchar(50),
    aplica_reavaluo varchar(2),
    aplica_sobretasa varchar(2),
    avaluo decimal(20,0),
    sobretasa decimal(20,0),
    primary key (id_proceso, rol)
);
*/

create table av30_param_predio.sne (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_sne_sne(id_ref) references av30_param_predio.sne(id),
    primary key(id)
);

create table av30_param_predio.sne_predio (
    id mediumint not null,
    rol varchar(15) not null,
    foreign key fk_snep_sne(id) references av30_param_predio.sne(id),
    primary key (id, rol)
);

/*
create table av30_param_predio.ubicacion (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    cod_ubicacion varchar(5) not null,
    primary key (id_proceso, rol)
);
*/

create table av30_param_predio.ubicacion (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_ubic_ubic(id_ref) references av30_param_predio.ubicacion(id),
    primary key(id)
);

create table av30_param_predio.ubicacion_predio (
    id mediumint not null,
    rol varchar(15) not null,
    cod_ubicacion varchar(5) not null,
    foreign key fk_ubip_ubic(id) references av30_param_predio.ubicacion(id),
    primary key (id, rol)
);
