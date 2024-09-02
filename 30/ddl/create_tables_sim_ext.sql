-- drop tables

-- drop table if exists av30_simulacion_ext.predio_terreno cascade;

-- create tables

create table av30_simulacion_ext.predio_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null, -- rol cnp
    -- datos para SAS
    num_linea_min int,
    cod_ah varchar(6), -- ah de linea de terreno, de parte, o de bien comun
    cod_excepcion varchar(5),
    factor_ah decimal(5,2),
    factor_altura decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(4,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_rebaja_camino decimal(5,2),
    factor_superficie decimal(5,2),
    valor_unitario decimal(10,0),
    primary key (id_proceso, rol)
);

create table av30_simulacion_ext.simulacion_totales (
    id_proceso mediumint not null,
    simulacion decimal(5,1) not null,
    descripcion varchar(100) not null,
    moneda_eac decimal(5,0),
    moneda_simulacion decimal(5,0),
    factor_terreno decimal(5,2) not null,
    factor_construccion decimal(5,2) not null,
    tasa decimal(5,3),
    num_predios mediumint not null,
    avaluo_terreno_vig decimal(20,0),
    avaluo_construccion_vig decimal(20,0),
    avaluo_total_vig decimal(20,0),
    avaluo_exento_vig decimal(20,0),
    avaluo_terreno_sim decimal(20,0),
    avaluo_construccion_sim decimal(20,0),
    avaluo_bc_sim decimal(20,0),
    avaluo_total_sim decimal(20,0),
    avaluo_exento_sim decimal(20,0),
    primary key (id_proceso)
);
