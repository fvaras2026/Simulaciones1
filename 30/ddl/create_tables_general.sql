use av30_general;

/* drop tables */
/*
drop table if exists av30_general.cambio_moneda cascade;
drop table if exists av30_general.caso_excepcional cascade;
drop table if exists av30_general.clase_definicion cascade;
drop table if exists av30_general.comuna cascade;
drop table if exists av30_general.condicion_construccion cascade;
drop table if exists av30_general.destino cascade;
drop table if exists av30_general.direccion_regional cascade;
drop table if exists av30_general.exencion cascade;
drop table if exists av30_general.rol_cambio_comuna cascade;

-- create functions
drop function if exists av30_general.nombre_moneda;
*/
delimiter //

create 
-- definer = jnavarro 
function av30_general.nombre_moneda(
    moneda int
) returns varchar(6) deterministic
begin
    return concat(cast((moneda div 10) as char(4)), '/', cast((moneda mod 10) as char(1)));
end;
//

delimiter ;

/* create tables */

create table av30_general.cambio_moneda (
    moneda1 decimal(5,0) not null,
    moneda1_nombre varchar(6) as (concat(cast((moneda1 div 10) as char(4)), '/', cast((moneda1 mod 10) as char(1)))),
    moneda2 decimal(5,0) not null,
    moneda2_nombre varchar(6) as (concat(cast((moneda2 div 10) as char(4)), '/', cast((moneda2 mod 10) as char(1)))),
    factor_actualizacion decimal(7,6) not null,
    primary key (moneda1, moneda2)
);

-- ver para que se esta usando
create table av30_general.caso_excepcional (
    codigo varchar(5) not null,
    nombre varchar(500) not null,
    factor decimal(4,2) not null,
    usa_factor_reportado decimal(1,0),
    primary key (codigo)
);

create table av30_general.clase_definicion (
    cod_clase varchar(5) not null,
    descripcion varchar(100) not null,
    tipo varchar(4) not null check (tipo in ('GALP','OBCI','OBCO','COTR')) 
         comment 'GALP (galpones), OBCI (obras civiles), OBCO (obras complementarias), COTR (construcciones tradicionales)',
    unidad varchar(2) not null check (unidad in ('m2','m3')),
    primary key (cod_clase)
);

create table av30_general.comuna (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    cod_direccion_regional varchar(5) not null,
    primary key (codigo)
);

create table av30_general.comuna_proceso (
    cod_comuna varchar(5) not null,
    primary key (cod_comuna)
);

create table av30_general.condicion_construccion (
    codigo varchar(5) not null,
    nombre varchar(50),
    factor decimal(4,2) not null,
    primary key (codigo)
);

create table av30_general.destino (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    primary key (codigo)
);

create table av30_general.direccion_regional (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    orden decimal(2),
    primary key (codigo)
);

create table av30_general.exencion (
    codigo varchar(5) not null,
    nombre varchar(50) null,
    factor decimal(4,2) not null,
    exencion_dfl2 decimal(1,0) not null, 
    primary key (codigo)
);

create table av30_general.exencion_lineas (
    codigo varchar(5) not null,
    nombre varchar(50) null,
    factor decimal(4,2) not null,
    primary key (codigo)
);

create table av30_general.rol_cambio_comuna (
    rol_cnp varchar(15) not null,
    cod_comuna_cnp varchar(5) not null,
    manzana_cnp varchar(5) not null,
    num_predio_cnp varchar(5) not null,
    rol_actual varchar(15) not null,
    cod_comuna_actual varchar(5) not null,
    manzana_actual varchar(5) not null,
    num_predio_actual varchar(5) not null,
    primary key (rol_cnp)
);

alter table av30_general.rol_cambio_comuna add index idx_rcc_ractual(rol_actual);
alter table av30_general.rol_cambio_comuna add index idx_rcc_rcnp(cod_comuna_cnp, manzana_cnp, num_predio_cnp);

create table av30_general.tipo_camino (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    primary key (codigo)
);

create table av30_general.tipo_carta (
    serie varchar(1) not null,
    es_futuro decimal(1,0) not null,
    es_afecto_simulacion decimal(1,0) not null,
    es_afecto_vigente decimal(1,0),
    alza_gradual_simulacion decimal(1,0),
    tipo_carta varchar(2) not null,
    unique (serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion)
);

insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion,                          tipo_carta) values('N', 0, 0, 0,    '01');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion,                          tipo_carta) values('N', 0, 1, 0,    '02');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('N', 1,    0,    '03');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('N', 0,    1, 0, '04');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('N', 0,    1, 1, '05');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('N', 1,    1,    '06');

insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 0,    0,    '01');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 0, 1, 0, '02');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 0, 1, 1, '03');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 1, 1, 0, '04');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 1, 1, 1, '05');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 1,    0,    '06');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 1,    1,    '07');

create table av30_general.uf (
    semestre decimal(5,0) not null,
    fecha date,
    valor decimal(10,2) not null,
    primary key (semestre)
);

alter table av30_general.comuna
    add foreign key fk_cmna_dreg (cod_direccion_regional)
        references av30_general.direccion_regional (codigo);
