drop table if exists av30_opt_cca.predio_avaluo;
drop table if exists av30_opt_cca.predio_avaluo_bc;
drop table if exists av30_opt_cca.predio_avaluo_partes;
drop table if exists av30_opt_cca.predio_avaluo_lineas;
drop table if exists av30_opt_cca.linea_avaluo;
drop table if exists av30_opt_cca.linea_construccion;
drop table if exists av30_opt_cca.proceso_piso_iteracion;
drop table if exists av30_opt_cca.proceso_piso;
drop table if exists av30_opt_cca.proceso;

create table av30_opt_cca.proceso (
    id int not null auto_increment,
    descripcion varchar(100),
    id_simulacion int not null,
    id_conjunto_predios int not null,
    num_iteraciones int not null,
    inicio datetime(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id)
    /*
    foreign key fk_pocc_proc(id_simulacion) 
        references av30_proceso.proceso(id),
    foreign key fk_pocc_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
    */
);

create table av30_opt_cca.proceso_piso (
    id_proceso int not null,
    piso int not null,
    num_predios int,
    inicio datetime(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id_proceso, piso),
    foreign key fk_opis_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);

create table av30_opt_cca.predio (
    id_proceso int not null,
    piso int not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    rol_padre varchar(15),
    tiene_bien_comun decimal(1),
    avaluo_terreno decimal(20,0),
    avaluo_lineas_terreno decimal(20,0),
    avaluo_partes_terreno decimal(20,0),
    avaluo_global decimal(20,0),
    factor_avaluo_global decimal(9,6),
    avaluo_muestra decimal(20,0),
    primary key (id_proceso, piso, rol),
    foreign key fk_pred(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);

create table av30_opt_cca.bien_comun (
    id_proceso int not null,
    piso int not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    num_bien_comun int,
    factor_prorrateo decimal(8,6) not null,
    primary key (id_proceso, piso, rol_predio, rol_bien_comun)
);

alter table av30_opt_cca.bien_comun add index idx_biecmn_predio(rol_predio);
alter table av30_opt_cca.bien_comun add index idx_biecmn_biecmn(rol_bien_comun);

create table av30_opt_cca.linea_c (
    id_proceso int not null,
    piso int not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    cod_clase varchar(5),
    calidad decimal(2,0),
    primary key (id_proceso, piso, rol, num_linea)
);

create table av30_opt_cca.linea_f (
    id_proceso int not null,
    piso int not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    cod_clase varchar(5),
    calidad decimal(2,0),
    -- factores construccion
    factor_grupo_comunal decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    factor_construccion_altura decimal(6,2),
    valor_unitario decimal(20,4) not null,
    primary key (id_proceso, piso, rol, num_linea)
);

create table av30_opt_cca.linea_a (
    id_proceso int not null,
    piso int not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    valor_unitario decimal(20,4) not null,
    factor_actualizacion decimal(7,6),
    avaluo decimal(20,0) not null,
    primary key (id_proceso, piso, rol, num_linea)
);

create table av30_opt_cca.proceso_piso_iteracion (
    id_proceso int not null,
    piso int not null,
    iteracion int not null,
    factor_construccion_altura decimal(5,2) not null,
    funcion_optimizacion decimal(20,4),
    es_optimo decimal(1),
    inicio datetime(3),
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id_proceso, piso, iteracion),
    foreign key fk_opii_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);

/*
create table av30_opt_cca.linea_construccion (
    id_proceso int not null,
    piso int not null,
    iteracion int not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    -- factores construccion
    factor_grupo_comunal decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    factor_construccion_altura decimal(6,2),
    valor_unitario decimal(20,4) not null,
    primary key (id_proceso, iteracion, rol, num_linea),
    foreign key fk_linc_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);
*/

create table av30_opt_cca.linea_avaluo (
    id_proceso int not null,
    piso int not null,
    iteracion int not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    -- factores
    factor_grupo_comunal decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    factor_construccion_altura decimal(6,2),
    -- avaluo
    valor_unitario decimal(10,0) not null,
    factor_actualizacion decimal(7,6),
    avaluo decimal(20,0) as (
       round(valor_unitario
           * superficie 
           * coalesce(factor_grupo_comunal, 1)
           * coalesce(factor_condicion, 1)
           * coalesce(factor_construccion_altura, 1)
           * coalesce(factor_corrector_comercial, 1)
           * coalesce(factor_depreciacion, 1)
           * coalesce(factor_guia_comercial, 1)
           * coalesce(factor_otros, 1)
       )),
    primary key (id_proceso, iteracion, rol, num_linea),
    foreign key fk_lina_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);

create table av30_opt_cca.predio_avaluo_lineas (
    id_proceso int not null,
    piso int not null,
    iteracion int not null,
    rol varchar(15) not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    primary key (id_proceso, iteracion, rol),
    foreign key fk_pali_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);

create table av30_opt_cca.predio_avaluo_bc (
    id_proceso int not null,
    piso int not null,
    iteracion int not null,
    rol varchar(15) not null,
    avaluo decimal(20,0) not null,
    primary key (id_proceso, iteracion, rol),
    foreign key fk_pabc_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);

create table av30_opt_cca.predio_avaluo_partes (
    id_proceso int not null,
    piso int not null,
    iteracion int not null,
    rol varchar(15) not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) as (avaluo_terreno + avaluo_construccion),
    primary key (id_proceso, iteracion, rol),
    foreign key fk_papa_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);

create table av30_opt_cca.predio_avaluo (
    id_proceso int not null,
    piso int not null,
    iteracion int not null,
    rol varchar(15) not null,
    avaluo_lineas_terreno decimal(20,0) not null,
    avaluo_lineas_construccion decimal(20,0) not null,
    avaluo_partes_terreno decimal(20,0),
    avaluo_partes_construccion decimal(20,0),
    avaluo_bienes_comunes decimal(20,0),
    avaluo_global decimal(20,0),
    factor_avaluo_global decimal(9,6),
    avaluo decimal(20,0) not null,
    avaluo_muestra decimal(20,0),
    primary key (id_proceso, iteracion, rol),
    foreign key fk_pava_pocc(id_proceso) 
        references av30_opt_cca.proceso(id)
        on delete cascade
);
