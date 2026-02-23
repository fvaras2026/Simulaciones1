-- drop tables
-- drop table if exists av30_catastro_ext.predio cascade;
-- drop table if exists av30_catastro_ext.predio_terreno cascade;

-- create tables

-- esta tabla no se ha estado usando...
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

create table av30_catastro_ext.piso_maximo (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    tiene_bien_comun decimal(1),
    num_lineas_terreno int not null,
    piso_maximo_propio decimal(3,0),
    piso_maximo_bc decimal(3,0),
    piso_maximo decimal(3,0) as (case when num_lineas_terreno > 0 
                                     then coalesce(piso_maximo_propio, 0) 
                                     else greatest(coalesce(piso_maximo_propio, 0), coalesce(piso_maximo_bc, 0)) 
                                 end),
    primary key (id_catastro, rol)
);

/* no se esta usando
create table av30_catastro_ext.piso_maximo_omision (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    primary key (id_catastro, rol)
);
*/

/* usado en version inicial de calculo de piso maximo
create table av30_catastro_ext.bien_comun (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    tipo varchar(1),  -- A/B, A: ninguna unidad tiene terreno propio, B: alguna unidad tiene terreno propio
    clase varchar(1), -- C/E: C (casa): tipo B, o tipo A sin lineas de construccion en piso 3 o superior; E (edificio): tipo A con alguna linea de construccion en piso 3+
    primary key (id_catastro, rol)
);
*/

-- usado en avaluo construccion ml
create table av30_catastro_ext.unidades_bc (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_unidades int not null,
    primary key (id_catastro, rol)
);

/*
create table av30_catastro_ext.dif_factor_altura (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    tipo_predio varchar(5) not null,
    tiene_bien_comun decimal(1),
    tipo_predio_ab varchar(1),
    tipo_predio_ce varchar(1),
    rol_bc_asociado varchar(15),
    piso_maximo_catastro decimal(3),
    piso_maximo_calculado decimal(3),
    factor_altura_catastro decimal(5,2),
    factor_altura_calculado decimal(5,2),
    primary key (id_catastro, rol, num_linea)
);

create table av30_catastro_ext.filtro_predio (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    primary key (id_catastro, rol)
);
*/

-- -----------------------------------------------------------------------------
-- avaluo exento recalculado

create table av30_catastro_ext.predio_avaluo_exento_recalc (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    primary key (id_catastro, rol)
);

create table av30_catastro_ext.predio_factor (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    cod_factor varchar(5) not null,
    factor_calc decimal(6,3),
    factor_ext decimal(6,3),
    factor decimal(6,3) as (coalesce(factor_ext, factor_calc)),
    primary key (id_catastro, rol, cod_factor)
);

create table av30_catastro_ext.predio_exencion_factores (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    cod_exencion varchar(5) not null,
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6),
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento decimal(20,0)
);

alter table av30_catastro_ext.predio_exencion_factores add index idx_cpef(id_catastro, rol);

create table av30_catastro_ext.predio_exencion_factor (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    avaluo decimal(20,0) not null,
    cod_exencion varchar(5) not null,
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6) not null,
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento decimal(20,0),
    primary key (id_catastro, rol)
);

create table av30_catastro_ext.predio_exencion_factor_dfl2_500 (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    factor decimal(10,8) not null,
    primary key (id_catastro, rol)
);

create table av30_catastro_ext.predio_exencion_lineas (
    id_catastro mediumint not null,
    rol varchar(15) not null, 
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    avaluo decimal(20,0) not null,
    cod_exencion varchar(5) not null,
    factor_exencion decimal(10,6),
    avaluo_exento decimal(20,0) as (factor_exencion * avaluo),
    primary key (id_catastro, rol, tipo, num_linea)
);

create table av30_catastro_ext.predio_exencion_linea (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_catastro, rol)
);

create table av30_catastro_ext.predio_exencion_destino (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    avaluo decimal(20,0) not null,
    cod_destino varchar(5) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_catastro, rol, cod_destino)
);

create table av30_catastro_ext.predio_exencion_partes (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_catastro, rol)
);

create table av30_catastro_ext.predio_exencion_plena (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_catastro, rol)
);

create table av30_catastro_ext.predio_avaluo_exento (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_exento decimal(20,0) not null,
    avaluo_exento_linea decimal(20,0),
    avaluo_exento_comuna decimal(20,0),
    avaluo_exento_destino decimal(20,0),
    avaluo_exento_factor decimal(20,0),
    avaluo_exento_partes decimal(20,0),
    avaluo_exento_plenos_derechos decimal(20,0),

    tipo_avaluo_exento varchar(5) as (
        case avaluo_exento
             when avaluo_exento_linea           then 'LINEA'
             when avaluo_exento_comuna          then 'COMNA'
             when avaluo_exento_destino         then 'DESTN'
             when avaluo_exento_factor          then 'FACTR'
             when avaluo_exento_partes          then 'PARTE'
             when avaluo_exento_plenos_derechos then 'PLEDE'
             else ''
        end),

    primary key (id_catastro, rol)
);

-- -----------------------------------------------------------------------------
-- foreign keys

alter table av30_catastro_ext.predio
    add foreign key fk_pred_pred (id_catastro, rol)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_linea_terreno
    add foreign key fk_prlt_pred (id_catastro, rol)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_terreno
    add foreign key fk_prte_pred (id_catastro, rol)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.piso_maximo
    add foreign key fk_pmax_pred (id_catastro, rol)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_avaluo_exento_recalc
    add foreign key fk_paer_pred (id_catastro, rol)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_factor
    add foreign key fk_prfa_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_factores
    add foreign key fk_pefs_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_factor
    add foreign key fk_pexf_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_factor_dfl2_500
    add foreign key fk_pefd_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_lineas
    add foreign key fk_pels_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_linea
    add foreign key fk_peli_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_destino
    add foreign key fk_pexd_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_partes
    add foreign key fk_pexh_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_exencion_plena
    add foreign key fk_pepl_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;

alter table av30_catastro_ext.predio_avaluo_exento
    add foreign key fk_paex_paer (id_catastro, rol)
        references av30_catastro_ext.predio_avaluo_exento_recalc (id_catastro, rol)
        on delete cascade;
