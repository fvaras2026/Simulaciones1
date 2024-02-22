use av30_param_predio;

-- drop tables
/*
drop table if exists av30_param_predio.dfl2 cascade;
drop table if exists av30_param_predio.exencion_predio cascade;
drop table if exists av30_param_predio.sne cascade;
drop table if exists av30_param_predio.ubicacion cascade;
*/

-- create tables

-- se alimenta de archivo BRTMPREBDFL2
create table av30_param_predio.dfl2 (
    id_proceso mediumint not null default -1,
    rol varchar(15),
    fraccion_dfl2 decimal(5,4), -- TODO: revisar, tal vez deberia ser not null
    primary key (id_proceso, rol)
);

create table av30_param_predio.exencion_predio (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    cod_exencion varchar(5) not null,
    factor_exencion decimal(4,2) not null,
    primary key (id_proceso, rol, cod_exencion)
);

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

create table av30_param_predio.ubicacion (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    cod_ubicacion varchar(5) not null,
    primary key (id_proceso, rol)
);
