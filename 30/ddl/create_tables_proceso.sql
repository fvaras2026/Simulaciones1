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
drop table if exists av30_proceso.serie cascade;
*/

-- create tables

create table av30_proceso.serie (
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
    eac_base varchar(10),
    serie varchar(1) not null check (serie in ('A','N')) comment 'A (agricola), N (no agricola)',
    detalle varchar(10),
    ano decimal(4,0) not null,
    descripcion varchar(100),
    moneda decimal(5,0) /* not null */,  -- semestre moneda: 20231, ...
    max_incremento_cuota_1 decimal(3,2),
    max_incremento_cuota_n decimal(3,2),
    procesa_solo_sne decimal(1,0) not null default 0,
    primary key (eac)
);

create table av30_proceso.coeficiente (
    coeficiente varchar(5) not null,
    serie varchar(1) not null,
    detalle varchar(10) not null,
    tipo varchar(1) not null, -- 'T', 'C', 'P' (terreno, construccion, predio)
    vers varchar(10) not null,
    nombre_coeficiente varchar(100),
    ano_inicio decimal(4),
    ano_fin decimal(4),
    primary key (coeficiente, serie, detalle, vers)
);

create table av30_proceso.tasas_eac (
    eac varchar(10) not null,
    cod_destino varchar(5) not null,
    avaluo_desde decimal(20,0) not null,
    avaluo_hasta decimal(20,0),
    tasa decimal(5,3) not null,
    primary key (eac, cod_destino, avaluo_desde)
);

create table av30_proceso.valor_terreno_eac (
    eac varchar(10) not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    valor decimal(20,4) not null,
    primary key (eac, cod_comuna, cod_ah)
);

create table av30_proceso.valor_construccion_eac (
    eac varchar(10) not null,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor decimal(20,4) not null,
    primary key (eac, cod_clase, calidad)
);

-- TODO: considerar eliminar las monedas, solo debe mantenerse moneda_simulacion!
--       los montos de avaluo y avaluo exento se deben indicar en eac.moneda,
--       y los montos relativos a giro en param_proceso.moneda_simulacion
create table av30_proceso.param_proceso (
    id mediumint not null auto_increment,

    nombre varchar(100),

    eac varchar(10) not null,
  
    es_simulacion0 decimal(1,0) not null default 0,

    factor_terreno decimal(6,4) not null default 1,
    factor_construccion decimal(6,4) not null default 1,

    ano_proceso decimal(4,0),
    ano_depreciacion decimal(4,0),

    moneda_simulacion decimal(5,0) not null,      -- semestre de la moneda a utilizar: 20231, ...
    
    beneficio_casa_patronal decimal(20,0),
    moneda_beneficio_casa_patronal decimal(5,0),  -- si null, -> moneda EAC

    monto_exencion_vigente decimal(20,0),         -- usado para calcular monto_exencion si este ultimo no se indica,
                                                  -- con crecimiento proporcional al avaluo (moneda: EAC vigente)
    monto_exencion decimal(20,0),                 -- si null, se calcula monto de exencion con regla de crecimiento proporcional con avaluo
    moneda_monto_exencion decimal(5,0),           -- si null, -> moneda EAC

    monto_cambio_tasa_vigente decimal(20,0),      -- usado para calcular monto_cambio_tasa si este ultimo no se indica,
                                                  -- con crecimiento proporcional al avaluo (moneda: EAC vigente)
    monto_cambio_tasa decimal(20,0),              -- si null, se calcula monto de tasa baja con regla de crecimiento proporcional con avaluo (TODO: revisar!)
    moneda_monto_cambio_tasa decimal(5,0),        -- si null, -> moneda EAC

    exencion_plenos_derechos decimal(20,0),
    moneda_exencion_plenos_derechos decimal(5,0), -- si null, -> moneda EAC

    tasa_agricola decimal(5,3),
    tasa_habitacional_tramo1 decimal(5,3),
    tasa_habitacional_tramo2 decimal(5,3),
    tasa_no_habitacional decimal(5,3),

    cuota_vigente_minima decimal(8,0),
    moneda_cuota_vigente_minima decimal(5,0),     -- si null, -> moneda simulacion

    cuota_base_minima decimal(8,0) not null,
    moneda_cuota_base_minima decimal(5,0),        -- si null, -> moneda simulacion

    usa_datos_catastro decimal(1,0) not null default 0,
    usa_valores_indicados decimal(1,0),           -- para usar valores de param, aun en sim 0
    exponente_calculo_coef_superficie decimal(15,10),
    min_coef_superficie decimal(5,2),
    calcula_monto_exencion decimal(1,0) not null default 0,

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
    primary key (id)
);

create table av30_proceso.proceso (
    id mediumint not null auto_increment,

    eac varchar(10) not null,

    -- simulacion informatica, o identificador logico interno si es de avaluaciones
    simulacion decimal(5,1) not null default -1,

    -- id simulacion catastro asociado
    id_catastro mediumint not null,

    -- id simulacion avaluo, en caso que se trate de una simulacion de tasas de contribuciones
    id_avaluo mediumint not null,

    id_param_proceso mediumint not null,

    rol varchar(15),
    cod_comuna varchar(5),
    id_conjunto_predios mediumint,

    tipo varchar(50) not null,
    es_final decimal(1,0) not null,
    descripcion varchar(100) not null,
    fecha_insert datetime not null default (concat(curdate(), ' ', curtime())),
    fecha_proceso datetime not null,
    finalizado decimal(1,0),
    eliminado decimal(1,0),
    
    tasa decimal(5,3),
    tasa_baja decimal(5,3),

    usa_ml_construccion decimal(1),

    -- parametros proceso
    -- TODO: revisar si tiene sentido que esto sea un parametro,
    --       o FAG esta simplemente relacionado al EAC,
    --       revisar tambien si es correcto,
    --       ahora estamos aplicando IPC al avaluo global
    id_param_factor_avaluo_global mediumint,       -- factores avaluo global, por EAC base

    -- parametros suelo (agricola)
    id_param_factor_distancia_camino mediumint,    -- factor distancia camino, por comuna, tipo camino y distancia a camino
    id_param_valor_suelo mediumint,                -- valores de suelo por comuna, sector y clase

    -- parametros terreno (no agricola)
    -- id_param_area_homogenea mediumint,             -- areas homogeneas
    id_param_datos_terreno_predio mediumint,       -- datos de terreno a nivel de predio
    id_param_datos_terreno_linea mediumint,        -- datos de terreno a nivel de linea
    id_param_factor_altura mediumint,              -- factor de altura, por comuna, area homogenea, y tramo de piso
    id_param_factor_frente_fondo mediumint,        -- factor frente-fondo, por rango de cuociente
    id_param_factor_superficie mediumint,          -- factor de superficie, por comuna, area homogenea, y tramo de superficie
    id_param_frente mediumint,                     -- frente de terreno
    id_param_valor_terreno mediumint,              -- valores de terreno por comuna y area homogenea

    -- parametros construccion
    id_param_coef_construccion_ml mediumint,       -- factor comercial, a nivel de predio/linea
    id_param_factor_comercial mediumint,           -- factor comercial, a nivel de predio/linea
    id_param_factor_construccion mediumint,        -- factor construccion, por comuna
    id_param_factor_construccion_altura mediumint, -- factor construccion, tramos de pisos por clase y calidad
    id_param_factor_depreciacion mediumint,        -- factor depreciacion, por clase de construccion
    id_param_sin_coef_altura mediumint,            -- predios sin factor pisos
    id_param_valor_construccion mediumint,         -- valores de construccion por clase y calidad

    -- parametros predio
    id_param_damnificado mediumint,                -- predios damnificados
    id_param_dfl2 mediumint,                       -- predios DFL/2
    id_param_exencion mediumint,                   -- exenciones
    id_param_sne mediumint,                        -- predios SNE
    id_param_tipo_sne_carta mediumint,             -- modificacion tipo SNE carta
    id_param_ubicacion mediumint,                  -- cambios de ubicacion en predios

    -- parametros giro
    id_param_comuna_exenta mediumint,              -- comunas exentas
    id_param_tasa mediumint not null,              -- estructura de tasas por comuna y destino
    id_param_bam mediumint,                        -- predios con beneficio adulto mayor
    id_param_sin_sobretasa mediumint,              -- predios sin sobretasa

    -- id test base, con los resultados esperados (para procesos de tipo test)
    id_test_base mediumint,                        -- -> av30_proceso.proceso.id
    id_test mediumint,                             -- -> av30_proceso.test.id

    ind_detencion decimal(1,0),

    /*
    -- resultados proceso
    ipc_eac_base decimal(10,6),

    -- columnas calculadas
    variacion_avaluo_no_futuro decimal(10,4) as (case when avaluo_vigente = 0 then 0 else avaluo_simulado / avaluo_vigente end),
    monto_exencion_con_ipc decimal(20,0) as (monto_exencion_base * coalesce(ipc_eac_base, 1)),
    monto_exencion_con_variacion decimal(20,0) as (monto_exencion_con_ipc * variacion_avaluo_no_futuro),
    monto_exencion decimal(20,0) as (coalesce(monto_exencion_ext, monto_exencion_con_variacion)),
    monto_tasa_baja_con_ipc decimal(20,0) as (monto_tasa_baja_base * ipc_eac_base),
    monto_tasa_baja_con_variacion decimal(20,0) as (monto_tasa_baja_con_ipc * variacion_avaluo_no_futuro),
    monto_tasa_baja decimal(20,0) as (coalesce(monto_tasa_baja_ext, monto_tasa_baja_con_variacion)),
    */

    primary key (id)
);

alter table av30_proceso.proceso add index simulacion(eac, simulacion, tipo);

/*
create table av30_proceso.eac_base (
    id_proceso mediumint not null default -1,
    eac_base varchar(10) not null,
    factor_avaluo_global decimal(9,6) not null,
    procesar int not null default 1,
    primary key (id_proceso, eac_base)
);
*/

create table av30_proceso.simulacion_sas (
    eac varchar(10) not null,
    simulacion mediumint not null,
    primary key (eac, simulacion)
);

create table av30_proceso.factor_avaluo_global (
    id_param mediumint not null,
    eac_base varchar(10) not null,
    factor_avaluo_global decimal(9,6) not null,
    primary key (id_param, eac_base)
);

create table avaluo30.tarea (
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

create table avaluo30.historia (
    id int not null auto_increment,
    fecha datetime default current_timestamp,
    texto varchar(100),
    primary key (id)
);

-- -----------------------------------------------------------------------------
-- foreign keys

alter table av30_proceso.coeficiente
    add foreign key fk_coef_srie (serie)
        references av30_proceso.serie (codigo)
        on delete cascade;

alter table av30_proceso.eac
    add foreign key fk_eac_srie (serie)
        references av30_proceso.serie (codigo)
        on delete cascade;

alter table av30_proceso.eac
    add foreign key fk_eacb_eac (eac_base)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.eac
    add foreign key fk_eacn_eac (eac_negocio)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.tasas_eac
    add foreign key fk_teac_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.valor_construccion_eac
    add foreign key fk_vcea_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.valor_terreno_eac
    add foreign key fk_vtea_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.param_proceso
    add foreign key fk_ppea_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.param_compuesto
    add foreign key fk_pcmp_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.param_compuesto
    add foreign key fk_pcmp_pcmp (id_ref)
        references av30_proceso.param_compuesto(id);

alter table av30_proceso.proceso
    add foreign key fk_proc_eac (eac)
        references av30_proceso.eac (eac);

alter table av30_proceso.proceso
    add foreign key fk_proc_cata (id_catastro)
        references av30_catastro.catastro (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_proc (id_avaluo)
        references av30_proceso.proceso (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pprc (id_param_proceso)
        references av30_proceso.param_proceso (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfag (id_param_factor_avaluo_global)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfdc (id_param_factor_distancia_camino)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pvsu (id_param_valor_suelo)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pdtp (id_param_datos_terreno_predio)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pdtl (id_param_datos_terreno_linea)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfal (id_param_factor_altura)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfff (id_param_factor_frente_fondo)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfsu (id_param_factor_superficie)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfre (id_param_frente)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pvte (id_param_valor_terreno)
        references av30_proceso.param_compuesto (id);

-- TODO: completar FKs de av30_proceso.proceso,
--       faltan parametros de construccion, predio, y giro

alter table av30_proceso.factor_avaluo_global
    add foreign key fk_favg_eac (eac_base)
        references av30_proceso.eac (eac);

alter table av30_proceso.factor_avaluo_global
    add foreign key fk_favg_prmc (id_param)
        references av30_proceso.param_compuesto(id);

/*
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
    calcula_avaluo_exento_habitacional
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
    0          -- calcula avaluo exento habitacional
    );
*/