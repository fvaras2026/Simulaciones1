use av30_param_giro;

-- drop tables
/*
drop table if exists av30_param_giro.param_bam_predio cascade;
drop table if exists av30_param_giro.param_bam cascade;
drop table if exists av30_param_giro.param_tramo_tasa;
drop table if exists av30_param_giro.param_tasas;
drop table if exists av30_param_giro.sin_sobretasa cascade;
drop table if exists av30_param_giro.tasas cascade;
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

create table av30_param_giro.bam
(
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_bam_bam(id_ref) references av30_param_giro.bam(id),
    primary key(id)
);

create table av30_param_giro.bam_predio (
    id mediumint not null,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    foreign key fk_bamp_bam(id) references av30_param_giro.bam(id),
    primary key (id, rol)
);

/*
-- predios exentos de sobretasa
create table av30_param_giro.sin_sobretasa (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_proceso, rol)
);
*/

create table av30_param_giro.sin_sobretasa (
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    foreign key fk_ssts_ssts(id_ref) references av30_param_giro.sin_sobretasa(id),
    primary key(id)
);

create table av30_param_giro.sin_sobretasa_predio (
    id mediumint not null,
    rol varchar(15) not null,
    foreign key fk_sstp_ssts(id) references av30_param_giro.sin_sobretasa(id),
    primary key (id, rol)
);

create table av30_param_giro.param_tasas
(
    id mediumint not null auto_increment,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    moneda_montos decimal(5,0) not null,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    primary key(id)
);

create table av30_param_giro.param_tramo_tasa
(
    id mediumint not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    avaluo_desde decimal(20,0) not null,
    avaluo_hasta decimal(20,0),
    tasa_ref decimal(5,3),
    param_avaluo_desde_reemplazo varchar(20), -- param avaluo que reemplaza a avaluo_desde al generar av30_param_giro.tasas: 'monto_exencion', 'monto_tasa_baja'
    param_avaluo_hasta_reemplazo varchar(20), -- param avaluo que reemplaza a avaluo_hasta al generar av30_param_giro.tasas: 'monto_exencion', 'monto_tasa_baka'
    param_tasa_reemplazo varchar(20),         -- param tasa que reemplaza a tasa al generar av30_param_giro.tasas: 'tasa', 'tasa_baja'
    foreign key fk_tramos_tasas(id) references av30_param_giro.param_tasas(id),
    unique (id, cod_comuna, cod_destino, avaluo_desde)
);

-- tabla desnormalizada, asume 3 rangos (y 2 tasas, min y max):
--   0       <= avaluo < avaluo1: tasa = 0
--   avaluo1 <= avaluo < avaluo2: tasa = tasa1 (min)
--   avaluo2 <= avaluo:           tasa = tasa2 (max)
-- se crean todas las combinaciones, para agilizar las busquedas
-- (se simplifican los joins, no hay nulls)
create table av30_param_giro.tasas
(
    id_proceso mediumint not null,
    cod_comuna varchar(5) not null,
    cod_destino varchar(5) not null,
    avaluo1 decimal(20,0) not null,
    tasa1 decimal(5,3) not null,
    avaluo2 decimal(20,0),
    tasa2 decimal(5,3),
    primary key (id_proceso, cod_comuna, cod_destino)
);

/*
alter table beneficio_adulto_mayor 
 add constraint fk_bamsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;
*/
