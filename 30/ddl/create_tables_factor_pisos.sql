-- drop tables
/*
drop table if exists av30_factor_pisos.optimizacion_param_predio cascade;
drop table if exists av30_factor_pisos.optimizacion_param cascade;
drop table if exists av30_factor_pisos.optimizacion_num_pisos cascade;
drop table if exists av30_factor_pisos.optimizacion cascade;
*/

-- create tables

-- TODO: agregar tablas muestra, ah_descartada

create table av30_factor_pisos.optimizacion (
    id int not null auto_increment,
    id_conjunto_predios mediumint not null,
    num_iteraciones int not null,
    descripcion varchar(100),
    inicio datetime(3) default current_timestamp(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    foreign key fk_opti_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade,
    primary key (id)
);

create table av30_factor_pisos.optimizacion_num_pisos (
    id int not null auto_increment,
    id_optimizacion int not null,
    id_conjunto_predios mediumint not null,
    num_pisos int not null,
    num_predios int,
    num_lineas_calidad1 int,
    num_lineas_calidad2 int,
    num_lineas_calidad3 int,
    num_lineas_calidad4 int,
    num_lineas_calidad5 int,
    inicio datetime(3) default current_timestamp(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    foreign key fk_opnp_opti(id_optimizacion) 
        references av30_factor_pisos.optimizacion(id)
        on delete cascade,
    foreign key fk_opnp_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade,
    primary key (id)
);

create table av30_factor_pisos.optimizacion_param (
    id_proceso int not null, -- referencia a av30_simulacion.proceso,
                             -- no creamos FK para poder eliminar el proceso
                             -- manteniento optimizacion_param
    id_optimizacion_num_pisos int not null,
    iteracion int not null,
    factor1 decimal(5,2) not null,
    factor2 decimal(5,2) not null,
    factor3 decimal(5,2) not null,
    factor4 decimal(5,2) not null,
    factor5 decimal(5,2) not null,
    num_predios_avaluo_ok int,
    es_optimo decimal(1),
    inicio datetime(3) default current_timestamp(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    foreign key fk_oppa_opnp(id_optimizacion_num_pisos) 
        references av30_factor_pisos.optimizacion_num_pisos(id)
        on delete cascade,
    primary key (id_proceso)
);

alter table av30_factor_pisos.optimizacion_param add index idx_opp_ite(id_optimizacion_num_pisos, iteracion);

create table av30_factor_pisos.optimizacion_param_predio (
    id_proceso int not null,
    rol varchar(15) not null,
    avaluo_muestra decimal(20,4),
    avaluo_simulacion decimal(20,4),
    diferencia_avaluo decimal(20,4) as (avaluo_simulacion - 0.6 * avaluo_muestra),
    foreign key fk_oppp_oppa(id_proceso) 
        references av30_factor_pisos.optimizacion_param(id_proceso)
        on delete cascade,
    primary key (id_proceso, rol)
);

alter table av30_factor_pisos.optimizacion_param_predio add index idx_opp_prc(id_proceso);

create table av30_factor_pisos.predio_descartado (
    rol varchar(15) not null,
    primary key (rol)
);
