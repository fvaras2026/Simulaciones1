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
