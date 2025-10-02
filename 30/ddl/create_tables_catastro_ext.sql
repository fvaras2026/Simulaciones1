-- drop tables
-- drop table if exists av30_catastro_ext.predio cascade;
-- drop table if exists av30_catastro_ext.predio_terreno cascade;

-- create tables

create table av30_catastro_ext.predio (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    -- datos para SAS
    sector varchar(3),    -- deberia pasar a predio_terreno?
    cod_clase varchar(5), -- deberia pasar a predio_terreno?
    num_lineas_terreno int,
    num_lineas_construccion int,
    num_bienes_comunes int,
    num_partes int,
    primary key (id_catastro, rol)
);

create table av30_catastro_ext.predio_linea_terreno (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    rol_asociado varchar(15) not null,
    tipo_rol_asociado varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    primary key (id_catastro, rol, rol_asociado, num_linea)
);

create table av30_catastro_ext.predio_terreno (
    id_catastro mediumint not null,
    rol varchar(15) not null, -- rol cnp
    -- datos para SAS
    rol_superficie_maxima varchar(15) not null,
    num_linea_superficie_maxima int not null,
    superficie decimal(11,2) not null,
    primary key (id_catastro, rol)
);

/*
create table av30_catastro_ext.predio_terreno (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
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
    primary key (id_catastro, rol)
);
*/

create table av30_catastro_ext.filtro_predio (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    primary key (id_catastro, rol)
);
