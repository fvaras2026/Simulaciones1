use av30_param_giro;

-- drop tables
/*
drop table if exists av30_param_giro.param_bam_predio cascade;
drop table if exists av30_param_giro.param_bam cascade;
drop table if exists av30_param_giro.sin_sobretasa cascade;
drop table if exists av30_param_giro.tramo_tasa;
*/

-- create tables

/*
create table av30_param_giro.beneficio_adulto_mayor (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    primary key (id_proceso, rol)
);
*/

create table av30_param_giro.bam (
    id_param mediumint not null,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    foreign key fk_bam_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

/*
-- predios exentos de sobretasa
create table av30_param_giro.sin_sobretasa (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_proceso, rol)
);
*/

-- TODO: llevar despues esta tabla a un esquema av30_param,
--       junto a otras tablas (ver la version oracle)
create table av30_param_giro.comuna_exenta (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    foreign key fk_coex_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna)
);

create table av30_param_giro.sin_sobretasa (
    id_param mediumint not null,
    rol varchar(15) not null,
    foreign key fk_ssts_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

/*
alter table beneficio_adulto_mayor 
 add constraint fk_bamsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;
*/
