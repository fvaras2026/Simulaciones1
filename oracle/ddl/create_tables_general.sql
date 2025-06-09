create table avl_general.comuna (
    codigo varchar2(5) not null,
    nombre varchar2(100) not null,
    cod_direccion_regional varchar2(5) not null,
    constraint cmna_pk primary key (codigo)
);

create table avl_general.exencion_lineas (
    codigo varchar2(5) not null,
    nombre varchar2(50) null,
    factor number(4,2) not null,
    constraint exnl_pk primary key (codigo)
);

create table avl_general.exencion_predios (
    codigo varchar2(5) not null,
    nombre varchar2(50) null,
    factor number(4,2) not null,
    exencion_dfl2 number(1) not null, 
    constraint exnp_pk primary key (codigo)
);

grant select on avl_general.exencion_predios to avl_proceso;

create table avl_general.ipc (
    moneda1 number(5) not null,
    moneda2 number(5) not null,
    ipc number(7,6) not null,
    constraint ipc_pk primary key (moneda1, moneda2)
);

grant select on avl_general.ipc to avl_calculo;

create table avl_general.rol_cambio_comuna (
    rol_cnp varchar2(15) not null,
    cod_comuna_cnp varchar2(5) not null,
    manzana_cnp varchar2(5) not null,
    predio_cnp varchar2(5) not null,
    rol_actual varchar2(15) not null,
    cod_comuna_actual varchar2(5) not null,
    manzana_actual varchar2(5) not null,
    predio_actual varchar2(5) not null,
    constraint rcco_pk primary key (rol_cnp)
);

create index avl_general.idx_rcco_ract on avl_general.rol_cambio_comuna(rol_actual);
create index avl_general.idx_rcco_rcnp on avl_general.rol_cambio_comuna(cod_comuna_cnp, manzana_cnp, predio_cnp);

grant select on avl_general.rol_cambio_comuna to avl_param;

-- AQUI VOY ...

create table avl_general.cambio_moneda (
    moneda1 number(5,0) not null,
    moneda1_nombre varchar2(6) as (concat(cast((moneda1 div 10) as char(4)), '/', cast((moneda1 mod 10) as char(1)))),
    moneda2 number(5,0) not null,
    moneda2_nombre varchar2(6) as (concat(cast((moneda2 div 10) as char(4)), '/', cast((moneda2 mod 10) as char(1)))),
    factor_actualizacion number(7,6) not null,
    primary key (moneda1, moneda2)
);

-- ver para que se esta usando
create table avl_general.caso_excepcional (
    codigo varchar2(5) not null,
    nombre varchar2(500) not null,
    factor number(4,2) not null,
    primary key (codigo)
);

create table avl_general.clase_definicion (
    cod_clase varchar2(5) not null,
    descripcion varchar2(100) not null,
    tipo varchar2(4) not null check (tipo in ('GALP','OBCI','OBCO','COTR')) 
         comment 'GALP (galpones), OBCI (obras civiles), OBCO (obras complementarias), COTR (construcciones tradicionales)',
    unidad varchar2(2) not null check (unidad in ('m2','m3')),
    primary key (cod_clase)
);

create table avl_general.comuna (
    codigo varchar2(5) not null,
    nombre varchar2(100) not null,
    cod_direccion_regional varchar2(5) not null,
    primary key (codigo)
);

create table avl_general.condicion_construccion (
    codigo varchar2(5) not null,
    nombre varchar2(50),
    factor number(4,2) not null,
    primary key (codigo)
);

create table avl_general.destino (
    codigo varchar2(5) not null,
    nombre varchar2(100) not null,
    primary key (codigo)
);

create table avl_general.direccion_regional (
    codigo varchar2(5) not null,
    nombre varchar2(100) not null,
    orden number(2),
    primary key (codigo)
);

create table avl_general.exencion (
    codigo varchar2(5) not null,
    nombre varchar2(50) null,
    factor number(4,2) not null,
    exencion_dfl2 number(1,0) not null, 
    primary key (codigo)
);

create table avl_general.exencion_lineas (
    codigo varchar2(5) not null,
    nombre varchar2(50) null,
    factor number(4,2) not null,
    primary key (codigo)
);

create table avl_general.tipo_camino (
    codigo varchar2(5) not null,
    nombre varchar2(100) not null,
    primary key (codigo)
);

create table avl_general.tipo_carta (
    serie varchar2(1) not null,
    es_futuro number(1,0) not null,
    es_afecto_simulacion number(1,0) not null,
    es_afecto_vigente number(1,0),
    alza_gradual_simulacion number(1,0),
    tipo_carta varchar2(2) not null,
    unique (serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion)
);

insert into avl_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion,                          tipo_carta) values('N', 0, 0, 0,    '01');
insert into avl_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion,                          tipo_carta) values('N', 0, 1, 0,    '02');
insert into avl_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('N', 1,    0,    '03');
insert into avl_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('N', 0,    1, 0, '04');
insert into avl_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('N', 0,    1, 1, '05');
insert into avl_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('N', 1,    1,    '06');

insert into avl_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 0,    0,    '01');
insert into avl_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 0, 1, 0, '02');
insert into avl_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 0, 1, 1, '03');
insert into avl_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 1, 1, 0, '04');
insert into avl_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 1, 1, 1, '05');
insert into avl_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 1,    0,    '06');
insert into avl_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 1,    1,    '07');
