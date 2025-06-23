use av30_param_giro;

-- drop tables
/*
drop table if exists av30_param_giro.param_bam_predio cascade;
drop table if exists av30_param_giro.param_bam cascade;
drop table if exists av30_param_giro.sin_sobretasa cascade;
drop table if exists av30_param_giro.tramo_tasa;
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

create table av30_param_giro.tasas (
    id_param mediumint not null,
    cod_destino varchar(5) not null,
    avaluo_desde decimal(20,0) not null, -- moneda EAC (que puede diferir de moneda simulacion)
    avaluo_hasta decimal(20,0),          -- moneda EAC (que puede diferir de moneda simulacion)
    tasa decimal(5,3) not null,
    foreign key fk_tasa_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_destino, avaluo_desde)
);

/*
create table av30_param_giro.tramo_tasa (
    id_param mediumint not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    avaluo_desde decimal(20,0) not null,
    avaluo_hasta decimal(20,0),
    tasa_ref decimal(5,3),
    param_avaluo_desde_reemplazo varchar(20), -- param avaluo que reemplaza a avaluo_desde al generar av30_param_giro.tasas: 'monto_exencion', 'monto_tasa_baja'
    param_avaluo_hasta_reemplazo varchar(20), -- param avaluo que reemplaza a avaluo_hasta al generar av30_param_giro.tasas: 'monto_exencion', 'monto_tasa_baka'
    param_tasa_reemplazo varchar(20),         -- param tasa que reemplaza a tasa al generar av30_param_giro.tasas: 'tasa', 'tasa_baja'
    foreign key fk_trta_prmc(id_param) references av30_proceso.param_compuesto(id),
    unique (id_param, cod_comuna, cod_destino, avaluo_desde)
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
*/

/*
alter table beneficio_adulto_mayor 
 add constraint fk_bamsim
    foreign key (id_proceso) 
    references proceso (id) 
    on delete cascade on update no action;
*/
