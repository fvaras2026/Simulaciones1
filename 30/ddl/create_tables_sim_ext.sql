-- drop tables

-- drop table if exists av30_simulacion_ext.predio cascade;

-- create tables

create table av30_simulacion_ext.predio (
    id_proceso mediumint not null,
    rol varchar(15) not null, -- rol cnp

    -- datos para SAS
    cod_ah varchar(6), -- ah de linea de terreno, de parte, o de bien comun
    cod_excepcion varchar(5),
    afecto_coef_comercial decimal(1,0),
    factor_ah decimal(5,2),
    factor_altura decimal(5,2),
    factor_comuna decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(4,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_rebaja_camino decimal(5,2),
    factor_superficie decimal(5,2),
    valor_unitario_terreno decimal(10,0),

    primary key (id_proceso, rol)
);
