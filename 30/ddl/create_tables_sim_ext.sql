-- drop tables

-- drop table if exists av30_simulacion_ext.predio_terreno cascade;

-- create tables

-- tabla auxiliar que reune datos de lineas de predios asociados (BC o hijos) al predio,
-- facilita la obtencion de la linea representativa, con su AH y sus factores
create table av30_simulacion_ext.predio_linea_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    rol_asociado varchar(15) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    primary key (id_proceso, rol, rol_asociado, num_linea)
);

create table av30_simulacion_ext.predio_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null, -- rol cnp
    -- datos para SAS
    rol_asociado varchar(15),
    num_linea int,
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
    factor_pisos decimal(6,2),

    valor_unitario decimal(10,0),
    primary key (id_proceso, rol)
);

create table av30_simulacion_ext.simulacion_resumen (
    id_proceso mediumint not null,
    simulacion decimal(5,1) not null,
    descripcion varchar(100) not null,
    moneda_eac decimal(5,0) not null,
    moneda_simulacion decimal(5,0) not null,
    factor_terreno decimal(5,2) not null,
    factor_construccion decimal(5,2) not null,
    tasa decimal(5,3) not null,
    num_predios mediumint not null,
    num_predios_afectos_vig mediumint not null,
    num_predios_afectos_sim mediumint not null,
    avaluo_terreno_vig decimal(20,0) not null,
    avaluo_construccion_vig decimal(20,0) not null,
    avaluo_total_vig decimal(20,0) not null,
    avaluo_exento_vig decimal(20,0) not null,
    avaluo_terreno_sim decimal(20,0) not null,
    avaluo_construccion_sim decimal(20,0) not null,
    avaluo_bc_sim decimal(20,0) not null,
    avaluo_total_sim decimal(20,0) not null,
    avaluo_exento_sim decimal(20,0) not null,
    cuota_comparacion decimal(20,0) not null,
    cuota_neta_1 decimal(20,0) not null,
    num_predios_alza_gradual mediumint not null,
    primary key (id_proceso)
);
