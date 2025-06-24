/* drop tables */
-- drop table if exists avaluo30.diferencia cascade;

create table avaluo30.dif_sim0_avaluo_linea (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo_linea varchar(5),
    num_linea decimal(4,0),
    diferencia varchar(100),
    unique (id_proceso, rol, tipo_linea, num_linea, diferencia)
);

create table avaluo30.dif_sim0_avaluo_predio (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    diferencia varchar(100) not null,
    primary key (id_proceso, rol, diferencia)
);

/*
create table avaluo30.diferencia(
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(30),
    cod_comuna varchar(5),
    tipo_linea varchar(5),
    num_linea decimal(4,0),
    sector varchar(5),
    cod_clase varchar(5),
    monto_diferencia decimal(20),
    situacion varchar(100),
    index idx_dif(rol)
);

create table avaluo30.conjunto_predios(
    id_conjunto mediumint not null default 1,
    comuna_cnp varchar(5),
    manzana_cnp varchar(5),
    predio_cnp varchar(5),
    comuna varchar(5) as (lpad(comuna_cnp, 5, '0')),
    manzana varchar(5) as (lpad(manzana_cnp, 5, '0')),
    predio varchar(5) as (lpad(predio_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio))
);

alter table avaluo30.conjunto_predios add index idx_cnjprd_rol(id_conjunto, rol);

create table avaluo30.revision(
    comuna varchar(5),
    manzana varchar(5),
    predio varchar(5),
    rol varchar(15) as (concat(lpad(comuna, 5, '0'), lpad(manzana, 5, '0'), lpad(predio, 5, '0'))),
    rol_bc varchar(15),
    descripcion varchar(100),
    situacion varchar(100)
);
*/