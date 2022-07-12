use avaluo20;

-- drop tables

drop table if exists simulacion cascade;
drop table if exists simulacion_actual cascade;
drop table if exists eac_operacion cascade;
drop table if exists eac_base cascade;
drop table if exists eac cascade;

-- create tables

create table eac
(
    eac varchar(10) not null,
    serie varchar(1) not null check (serie in ('A','N')) comment 'A (agricola), N (no agricola)',
    ano decimal(4,0) not null,
    descripcion varchar(100),
    primary key (eac)
);

create table eac_base
(
    eac varchar(10) not null,
    eac_base varchar(10) not null,
    ipc decimal(8,2) not null,
    factor_actualizacion decimal(7,6),
    primary key (eac, eac_base)
);

create table eac_operacion
(
    eac varchar(10) not null,
    primary key (eac)
);

create table simulacion
(
    id mediumint not null auto_increment,

    -- simulacion informatica, o identificador logico interno si es de avaluaciones
    simulacion decimal(4,0) not null default -1,

    -- simulacion catastro asociado (TODO: deberia ser id_simulacion_catastro, y obtenerse automaticamente al procesar!)
    simulacion_catastro mediumint,

    -- id simulacion avaluo, en caso que se trate de una simulacion de tasas de contribuciones
    id_simulacion_avaluo mediumint,

    eac varchar(10) not null,
    
    origen varchar(5) not null default 'A', 
        -- A: Avaluaciones
        -- C: Catastro (no es simulacion, sino reavaluo anterior)
        -- I: Informatica
        -- T: cambio de Tasas

    tipo varchar(5) not null check (tipo in ('P','R','T')) comment 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)',
    es_final decimal(1,0) not null,
    descripcion varchar(100) not null,
    fecha_creacion datetime not null,
    fecha_proceso datetime not null,
    max_incremento_cuota_1 decimal(5,3) not null,         -- 0.25
    max_incremento_cuota_anual decimal(5,3) not null,     -- 0.1
    factor_contribucion_adicional decimal(7,5) not null,  -- 0.00025
    tasa_menor decimal(5,3) not null,
    tasa_mayor decimal(5,3) not null,
    cuota_base_minima decimal(8,2) not null,
    ipc_desde_creacion decimal(10,6) not null,
    factor_pc decimal(9,2) not null,
    factor_linea_terreno decimal(5,2) not null,
    factor_linea_construccion decimal(5,2) not null,
    factor_r decimal(3,1) not null default 1,
    piso_ref decimal(3,0) not null,
    uf decimal(8,2) not null,
    avaluo_exento_hab_anterior decimal(20,0) not null,
    avaluo_cambio_tasa_anterior decimal(20,0) not null,
    avaluo_total_anterior decimal(20,0),
    avaluo_total decimal(20,0),
    variacion_avaluo decimal(5,3) as (case when avaluo_total_anterior = 0 then 0 else avaluo_total / avaluo_total_anterior end),

    avaluo_exento_hab_calc decimal(20,0) as (variacion_avaluo * avaluo_exento_hab_anterior),
    avaluo_exento_hab_ext decimal(20,0),
    avaluo_exento_hab decimal(20,0) as (coalesce(avaluo_exento_hab_ext, avaluo_exento_hab_calc)),

    avaluo_cambio_tasa_calc decimal(20,0) as (variacion_avaluo * avaluo_cambio_tasa_anterior),
    avaluo_cambio_tasa_ext decimal(20,0),
    avaluo_cambio_tasa decimal(20,0) as (coalesce(avaluo_cambio_tasa_ext, avaluo_cambio_tasa_calc)),

    avaluo_no_agricola_exencion_total decimal(20,0), -- monto para exencion total, ley 17.235
    
    primary key (id),
    unique (eac, origen, simulacion)
);

create table simulacion_actual
(
    id_simulacion_10 mediumint,
    id_simulacion_20 mediumint
);

create table tarea(
    id int not null auto_increment,
    id_simulacion mediumint not null,
    cod_comuna varchar(5) not null,
    tarea varchar(500) not null,
    inicio datetime(3) not null,
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id),
    unique (id_simulacion, cod_comuna, tarea)
);


alter table eac_base 
 add constraint fk_ebaeac_eac
    foreign key (eac) 
    references eac (eac) 
    on delete no action on update no action;

alter table eac_base 
 add constraint fk_ebaeac_eacbase
    foreign key (eac_base) 
    references eac (eac) 
    on delete no action on update no action;

alter table simulacion 
 add constraint fk_simeac
    foreign key (eac) references eac (eac) 
    on delete cascade on update no action;
