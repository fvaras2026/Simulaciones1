use av30_param_predio;

-- drop tables
/*
drop table if exists av30_param_predio.dfl2 cascade;
drop table if exists av30_param_predio.sne cascade;
drop table if exists av30_param_predio.ubicacion cascade;
*/

-- create tables

-- se alimenta de archivo BRTMPREBDFL2
create table av30_param_predio.dfl2 (
    id_param mediumint not null,
    rol varchar(15) not null,
    fraccion_dfl2 decimal(5,4), -- TODO: revisar, tal vez deberia ser not null
    foreign key fk_dfl2_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

create table av30_param_predio.exencion (
    id_param mediumint not null,
    tipo varchar(1) not null, -- valores: L (linea), P (predio)
    codigo varchar(5) not null,
    nombre varchar(50) null,
    factor decimal(4,2) not null,
    exencion_dfl2 decimal(1,0) not null, 
    foreign key fk_exnc_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, tipo, codigo)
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
    id_param mediumint not null,
    rol varchar(15) not null,
    tiene_sobretasa int not null,
    foreign key fk_sne_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

create table av30_param_predio.tipo_sne_carta (
    id_param mediumint not null,
    rol varchar(15) not null,
    tipo_sne_carta decimal(1) not null,
    foreign key fk_tsne_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

create table av30_param_predio.damnificado (
    id_param mediumint not null,
    rol varchar(15) not null,
    estado varchar(1),
    foreign key fk_damn_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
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
    id_param mediumint not null,
    rol varchar(15) not null,
    cod_ubicacion varchar(5) not null,
    foreign key fk_ubic_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);
