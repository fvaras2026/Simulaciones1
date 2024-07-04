use av30_proceso;

-- drop tables
/*
drop table if exists av30_proceso.factor_avaluo_global cascade;
drop table if exists av30_proceso.param_compuesto cascade;
drop table if exists av30_proceso.param_proceso cascade;
drop table if exists av30_proceso.proceso cascade;
drop table if exists av30_proceso.tasas cascade;
drop table if exists av30_proceso.tasa cascade;
drop table if exists av30_proceso.eac cascade;
drop table if exists av30_proceso.tipo_serie cascade;
*/

-- create tables

create table av30_proceso.tipo_serie (
    codigo varchar(1) not null check (codigo in ('A','N')) comment 'A (agricola), N (no agricola)',
    detalle varchar(10) not null, -- completa (opcionalmente) la llave: SNE, etc.
    nombre varchar(100),
    num_cuotas mediumint not null, -- # cuotas semestrales
    procesa_suelo decimal(1,0) not null,
    procesa_terreno decimal(1,0) not null,
    incluye_sobretasa decimal(1,0) not null,
    incluye_adicional_025 decimal(1,0) not null,
    primary key (codigo, detalle)
);

create table av30_proceso.eac (
    eac varchar(10) not null,
    eac_negocio varchar(10) not null,
    serie varchar(1) not null check (serie in ('A','N')) comment 'A (agricola), N (no agricola)',
    detalle varchar(10),
    ano decimal(4,0) not null,
    descripcion varchar(100),
    moneda decimal(5,0) /* not null */,  -- semestre moneda: 20231, ...
    procesa_solo_sne decimal(1,0) not null default 0,
    max_incremento_cuota_1 decimal(3,2),
    max_incremento_cuota_n decimal(3,2),
    primary key (eac)
);

create table av30_proceso.uso_coeficiente (
    coeficiente varchar(5) not null,
    serie varchar(1) not null,
    detalle varchar(10) not null,
    nombre_coeficiente varchar(100),
    ano_inicio decimal(4),
    ano_fin decimal(4),
    primary key (coeficiente, serie, detalle)
);

create table av30_proceso.tasa (
    eac varchar(10) not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    avaluo_desde decimal(20,0) not null,
    avaluo_hasta decimal(20,0),
    tasa decimal(5,3) not null,
    unique (eac, cod_comuna, cod_destino, avaluo_desde)
);

-- tabla desnormalizada, asume 3 rangos (y 2 tasas, min y max):
--   0       <= avaluo < avaluo1: tasa = 0
--   avaluo1 <= avaluo < avaluo2: tasa = tasa1 (min)
--   avaluo2 <= avaluo:           tasa = tasa2 (max)
create table av30_proceso.tasas (
    eac varchar(10) not null,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    avaluo1 decimal(20,0) not null,
    tasa1 decimal(5,3) not null,
    avaluo2 decimal(20,0),
    tasa2 decimal(5,3),
    unique (eac, cod_comuna, cod_destino)
);

create table av30_proceso.param_proceso (
    id mediumint not null auto_increment,

    nombre varchar(100),

    eac varchar(10) not null,
  
    es_simulacion0 decimal(1,0) not null default 0,

    factor_terreno decimal(5,2) not null default 1,
    factor_construccion decimal(5,2) not null default 1,

    ano_depreciacion decimal(4,0),

    moneda_simulacion decimal(5,0) not null,      -- semestre de la moneda a utilizar: 20231, ...
    
    beneficio_casa_patronal decimal(20,0),
    moneda_beneficio_casa_patronal decimal(5,0),  -- si null, -> moneda EAC

    monto_exencion decimal(20,0),                 -- si null, se calcula monto de exencion con regla de crecimiento proporcional con avaluo
    moneda_monto_exencion decimal(5,0),           -- si null, -> moneda EAC

    monto_tasa_baja decimal(20,0),                -- si null, se calcula monto de tasa baja con regla de crecimiento proporcional con avaluo (TODO: revisar!)
    moneda_monto_tasa_baja decimal(5,0),          -- si null, -> moneda EAC

    exencion_plenos_derechos decimal(20,0),
    moneda_exencion_plenos_derechos decimal(5,0), -- si null, -> moneda EAC

    cuota_vigente_minima decimal(8,0),
    moneda_cuota_vigente_minima decimal(5,0),     -- si null, -> moneda simulacion

    cuota_base_minima decimal(8,0) not null,
    moneda_cuota_base_minima decimal(5,0),        -- si null, -> moneda simulacion

    usa_datos_catastro decimal(1,0) not null default 0,
    calcula_factor_frente_fondo decimal(1,0) not null default 0,

    primary key (id)
);

create table av30_proceso.param_compuesto (
    id mediumint not null auto_increment,
    nombre varchar(50) not null,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    -- informacion particular para ciertos parametros
    tipo_moneda_montos varchar(5), -- '$', 'UF', o algun otro, por el momento solo soportamos '$'
    moneda_montos decimal(5,0),    -- semestre moneda, si tipo_moneda_montos = '$'
    foreign key fk_pcmp_pcmp(id_ref) references av30_proceso.param_compuesto(id),
    primary key (id)
);

create table av30_proceso.proceso (
    id mediumint not null auto_increment,

    eac varchar(10) not null,

    -- simulacion informatica, o identificador logico interno si es de avaluaciones
    simulacion decimal(5,1) not null default -1,

    id_param_proceso mediumint not null,

    tasa decimal(5,3),
    tasa_baja decimal(5,3),

    -- parametros proceso
    id_param_factor_avaluo_global mediumint,       -- factores avaluo global, por EAC base

    -- parametros suelo (agricola)
    id_param_factor_distancia_camino mediumint,    -- factor distancia camino, por comuna, tipo camino y distancia a camino
    id_param_valor_suelo mediumint,                -- valores de suelo por comuna, sector y clase

    -- parametros terreno (no agricola)
    id_param_datos_terreno_predio mediumint,       -- datos de terreno a nivel de predio
    id_param_datos_terreno_linea mediumint,        -- datos de terreno a nivel de linea
    id_param_factor_altura mediumint,              -- factor de altura, por comuna, area homogenea, y tramo de piso
    id_param_factor_superficie mediumint,          -- factor de superficie, por comuna, area homogenea, y tramo de superficie
    id_param_frente mediumint,                     -- frente de terreno
    id_param_valor_terreno mediumint,              -- valores de terreno por comuna y area homogenea

    -- parametros construccion
    id_param_factor_comercial mediumint,           -- factor comercial, a nivel de predio/linea
    id_param_factor_construccion mediumint,        -- factor construccion, por comuna
    id_param_factor_depreciacion mediumint,        -- factor depreciacion, por clase de construccion
    id_param_valor_construccion mediumint,         -- valores de construccion por clase y calidad

    -- parametros predio
    id_param_damnificado mediumint,                -- predios damnificados
    id_param_dfl2 mediumint,                       -- predios DFL/2
    id_param_sne mediumint,                        -- predios SNE
    id_param_tipo_sne_carta mediumint,             -- modificacion tipo SNE carta
    id_param_ubicacion mediumint,                  -- cambios de ubicacion en predios

    -- parametros giro
    id_param_tasa mediumint not null,              -- estructura de tasas por comuna y destino
    id_param_bam mediumint,                        -- predios con beneficio adulto mayor
    id_param_sin_sobretasa mediumint,              -- predios sin sobretasa

    -- id simulacion catastro asociado
    id_catastro mediumint not null,

    -- id simulacion avaluo, en caso que se trate de una simulacion de tasas de contribuciones
    id_avaluo mediumint not null,

    -- id test base, con los resultados esperados (para procesos de tipo test)
    id_test_base mediumint,                        -- -> av30_proceso.proceso.id
    id_test mediumint,                             -- -> av30_proceso.test.id

    tipo varchar(50) not null,
    es_final decimal(1,0) not null,
    descripcion varchar(100) not null,
    fecha_insert datetime not null default (concat(curdate(), ' ', curtime())),
    fecha_proceso datetime not null,
    finalizado decimal(1,0),
    eliminado decimal(1,0),

    -- TODO: debe pasar a estructura de valores de terreno/construccion
    moneda_construccion decimal(5,0), -- semestre moneda utilizada: el programa debe actualizar montos, si difiere de eac.moneda
    moneda_terreno decimal(5,0), -- semestre moneda utilizada: el programa debe actualizar montos, si difiere de eac.moneda
    
    -- resultados proceso
    avaluo_vigente decimal(20,0),
    avaluo_simulado decimal(20,0),
    monto_exencion_base decimal(20,0),
    monto_exencion_ext decimal(20,0),
    monto_tasa_baja_base decimal(20,0),
    monto_tasa_baja_ext decimal(20,0),
    ipc_eac_base decimal(10,6),

    -- columnas calculadas
    variacion_avaluo_no_futuro decimal(10,4) as (case when avaluo_vigente = 0 then 0 else avaluo_simulado / avaluo_vigente end),
    monto_exencion_con_ipc decimal(20,0) as (monto_exencion_base * coalesce(ipc_eac_base, 1)),
    monto_exencion_con_variacion decimal(20,0) as (monto_exencion_con_ipc * variacion_avaluo_no_futuro),
    monto_exencion decimal(20,0) as (coalesce(monto_exencion_ext, monto_exencion_con_variacion)),
    monto_tasa_baja_con_ipc decimal(20,0) as (monto_tasa_baja_base * ipc_eac_base),
    monto_tasa_baja_con_variacion decimal(20,0) as (monto_tasa_baja_con_ipc * variacion_avaluo_no_futuro),
    monto_tasa_baja decimal(20,0) as (coalesce(monto_tasa_baja_ext, monto_tasa_baja_con_variacion)),

    primary key (id)
);

alter table av30_proceso.proceso add index simulacion(eac, simulacion, tipo);

create table av30_proceso.proceso_bak (
    id mediumint not null auto_increment,

    -- simulacion informatica, o identificador logico interno si es de avaluaciones
    simulacion decimal(5,1) not null default -1,

    -- id simulacion catastro asociado
    id_catastro mediumint,

    -- id simulacion avaluo, en caso que se trate de una simulacion de tasas de contribuciones
    id_avaluo mediumint,

    eac varchar(10) not null,
    
    tipo varchar(20) not null,
    tipo_simulacion varchar(5) not null check (tipo_simulacion in ('P','R','T')) comment 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)',
    es_simulacion0 decimal(1,0) not null,
    es_final decimal(1,0) not null,
    descripcion varchar(100) not null,
    fecha_proceso datetime not null,
    cuota_base_minima decimal(8,2) not null,
    -- num_cuotas mediumint not null, -- cuotas semestrales
    factor_terreno decimal(5,2) not null,
    factor_construccion decimal(5,2) not null,
    piso_ref decimal(3,0) not null,
    ano_depreciacion decimal(4,0),
    beneficio_casa_patronal decimal(20,0),
    exencion_plenos_derechos decimal(20,0), -- monto para exencion total (plenos derechos), ley 17.235
    tipo_moneda_construccion varchar(2) not null, -- '$', 'UF'
    tipo_moneda_terreno varchar(2) not null, -- '$', 'UF'
    moneda_construccion decimal(5,0), -- semestre moneda utilizada: el programa debe actualizar montos, si difiere de eac.moneda
    moneda_terreno decimal(5,0), -- semestre moneda utilizada: el programa debe actualizar montos, si difiere de eac.moneda
    monto_uf decimal(8,2), -- deberia haber una tabla con la uF por semestre
    moneda_simulacion decimal(5,0) not null, -- semestre de la moneda a utilizar: 20231, ...
    
    usa_datos_catastro decimal(1,0) not null default 0,
    -- calcula_avaluo_exento_habitacional decimal(1,0) not null default 1,
    calcula_factor_frente_fondo decimal(1,0) not null default 1,
    calcula_factor_rebaja_camino decimal(1,0) not null default 1,
    calcula_montos_exencion decimal(1,0) not null default 1,
    calcula_contribuciones decimal(1,0) not null default 1,
    -- calcula_cuota_comparacion decimal(1,0) not null default 1,

    -- resultados proceso
    avaluo_vigente decimal(20,0),
    avaluo_simulado decimal(20,0),
    ipc_eac_base decimal(10,6),

    -- columnas calculadas
    nombre varchar(210) as (concat(lpad(cast(cast(simulacion as decimal) as char(10)), 2, '0'), ' - ', descripcion)),
    variacion_avaluo_no_futuro decimal(10,4) as (case when avaluo_vigente = 0 then 0 else avaluo_simulado / avaluo_vigente end),

    primary key (id),
    unique (eac, simulacion)
);

/*
create table av30_proceso.eac_base (
    id_proceso mediumint not null default -1,
    eac_base varchar(10) not null,
    factor_avaluo_global decimal(9,6) not null,
    procesar int not null default 1,
    primary key (id_proceso, eac_base)
);
*/

create table av30_proceso.factor_avaluo_global (
    id_param mediumint not null,
    eac_base varchar(10) not null,
    factor_avaluo_global decimal(9,6) not null,
    foreign key fk_favg_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, eac_base)
);

/*
create table proceso_tasa (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    desde_avaluo decimal(20,0) not null,
    hasta_avaluo decimal(20,0),
    tasa decimal(5,3) not null,
    descripcion varchar(100),
    unique (id_proceso, cod_comuna, cod_destino, desde_avaluo)
);

-- tabla desnormalizada, asume 3 rangos (y 2 tasas, min y max):
--   0       <= avaluo < avaluo1: tasa = 0
--   avaluo1 <= avaluo < avaluo2: tasa = tasa1 (min)
--   avaluo2 <= avaluo:           tasa = tasa2 (max)
create table proceso_tasa_2 (
    id_proceso mediumint not null default -1,
    cod_comuna varchar(5),
    cod_destino varchar(5),
    avaluo1 decimal(20,0) not null,
    tasa1 decimal(5,3) not null,
    avaluo2 decimal(20,0),
    tasa2 decimal(5,3),
    descripcion varchar(100),
    unique (id_proceso, cod_comuna, cod_destino)
);

create table proceso_export (
    id_proceso mediumint
);

create table tarea (
    id int not null auto_increment,
    id_proceso mediumint not null,
    cod_comuna varchar(5) not null,
    tarea varchar(500) not null,
    inicio datetime(3) not null,
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id),
    unique (id_proceso, cod_comuna, tarea)
);

create table ultima_simulacion(
    id_proceso mediumint
);


alter table eac_base 
 add constraint fk_ebaeac_prc
    foreign key (id_proceso) 
    references proceso (id) 
    on delete no action on update no action;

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

alter table eac_tasa
 add constraint fk_etaeac
    foreign key (eac) 
    references eac (eac) 
    on delete no action on update no action;

alter table proceso 
 add constraint fk_simeac
    foreign key (eac)
    references eac (eac) 
    on delete cascade on update no action;

alter table proceso_tasa
 add constraint fk_ptapro
    foreign key (id_proceso) 
    references proceso (id) 
    on delete no action on update no action;


insert into avaluo30.proceso(
    id,
    simulacion,
    eac,
    tipo,
    tipo_simulacion,
    es_final,
    descripcion,
    fecha_creacion,
    fecha_proceso,
    cuota_base_minima,
    factor_terreno,
    factor_construccion,
    piso_ref,
    tipo_moneda_terreno,
    tipo_moneda_construccion,
    moneda_terreno,
    moneda_construccion,
    monto_uf,
    moneda_simulacion,
    procesa_solo_sne,
    calcula_avaluo_exento_habitacional,
    calcula_factor_frente_fondo
)
values(
    -1,        -- id
    -1,        -- simulacion
    '15',      -- eac
    'default', -- tipo
    'P',       -- tipo simulacion: poblamiento
    0,         -- es final
    'default', -- descripcion
    now(),     -- fecha creacion
    sysdate(), -- fecha proceso
    15064,     -- cuota base minima
    1,         -- factor terreno
    1,         -- factor construccion
    5,         -- piso ref
    '$',       -- tipo moneda terreno
    '$',       -- tipo moneda construccion
    20212,     -- moneda terreno
    20212,     -- moneda construccion
    29766.28,  -- monto UF
    20231,     -- moneda giro
    1,         -- procesa solo SNE
    0,         -- calcula avaluo exento habitacional
    0          -- calcula coef frente fondo
    );
*/