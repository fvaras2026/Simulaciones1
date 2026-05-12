use av30_simulacion;

-- drop tables
/*
drop table if exists av30_simulacion.predio_avaluo_exento cascade;
drop table if exists av30_simulacion.predio_exencion_comuna cascade;
drop table if exists av30_simulacion.predio_exencion_destino cascade;
drop table if exists av30_simulacion.predio_exencion_factor cascade;
drop table if exists av30_simulacion.predio_exencion_partes cascade;
drop table if exists av30_simulacion.predio_exencion_plena cascade;
drop table if exists av30_simulacion.predio_avaluo_bc cascade;
drop table if exists av30_simulacion.predio_avaluo_lineas cascade;
drop table if exists av30_simulacion.predio_avaluo_partes cascade;
drop table if exists av30_simulacion.predio_avaluo cascade;
drop table if exists av30_simulacion.predio cascade;

-- otros
drop table if exists av30_simulacion.prueba cascade;
*/

-- create tables

create table av30_simulacion.uso_coeficientes (
    id_proceso mediumint not null,

    -- versiones coeficientes terreno
    altura                          varchar(30),
    caso_excepcional                varchar(30),
    corrector_terreno               varchar(30),
    frente_fondo                    varchar(30),
    guia_terreno                    varchar(30),
    superficie                      varchar(30),

    -- versiones coeficientes suelo agricola
    distancia_camino                varchar(30),

    -- versiones coeficientes construccion
    condicion_especial_construccion varchar(30),
    construccion_altura             varchar(30),
    corrector_comercial             varchar(30),
    depreciacion                    varchar(30),
    grupo_comunal                   varchar(30),
    guia_comercial                  varchar(30),
    otros                           varchar(30),

    primary key (id_proceso),
    foreign key fk_ucoe_proc(id_proceso) references av30_proceso.proceso(id)
);

create table av30_simulacion.predio (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    cod_comuna varchar(5) not null,  -- comuna actual
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    es_futuro decimal(1,0) not null,
    primary key (id_proceso, rol),
    foreign key fk_sprc_proc(id_proceso) references av30_proceso.proceso(id)
);

/*
alter table av30_simulacion.predio
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5));
*/

alter table av30_simulacion.predio add index idx_prd_cmn(id_proceso, cod_comuna);

create table av30_simulacion.predio_factor (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    cod_factor varchar(5) not null,
    factor_calc decimal(6,3),
    factor_ext decimal(6,3),
    factor decimal(6,3) as (coalesce(factor_ext, factor_calc)),
    primary key (id_proceso, rol, cod_factor)
);

create table av30_simulacion.predio_avaluo_lineas (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion_patronal decimal(20,0) not null,
    avaluo_construccion_no_patronal decimal(20,0) not null,
    avaluo_construccion_m3 decimal(20,0) not null, -- solo para construcciones OB, W, SA, SB, EA, EB
    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_avaluo_bc (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_terreno_bc1 decimal(20,0) not null,
    avaluo_bc1 decimal(20,0) not null,
    avaluo_terreno_bc2 decimal(20,0) not null,
    avaluo_bc2 decimal(20,0) not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo decimal(20,0) not null,
    avaluo_construccion_bc1 decimal(20,0) as (avaluo_bc1 - avaluo_terreno_bc1),
    avaluo_construccion_bc2 decimal(20,0) as (avaluo_bc2 - avaluo_terreno_bc2),
    avaluo_construccion decimal(20,0) as (avaluo - avaluo_terreno),
    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_avaluo_partes (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) as (avaluo_terreno + avaluo_construccion),
    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    
    -- pasa a av30_catastro.predio_ext
    -- num_lineas_suelo mediumint not null,
    -- num_lineas_terreno mediumint not null,
    -- num_lineas_construccion mediumint not null,
    -- num_bienes_comunes mediumint,
    -- num_partes mediumint,

    avaluo_lineas_terreno decimal(20,0) not null,
    avaluo_lineas_construccion decimal(20,0) not null,
    avaluo_lineas_construccion_m3 decimal(20,0) not null, -- solo para construcciones OB, W, SA, SB, EA, EB
    avaluo_partes_terreno decimal(20,0),
    avaluo_partes_construccion decimal(20,0),
    avaluo_bienes_comunes_terreno decimal(20,0),
    avaluo_bienes_comunes_construccion decimal(20,0),
    avaluo_bienes_comunes decimal(20,0),
    avaluo_global decimal(20,0),
    factor_avaluo_global decimal(9,6),
    
    avaluo_calc decimal(20,0) not null,
    avaluo_ext decimal(20,0),

    avaluo_partes decimal(20,0) as (case when avaluo_partes_terreno is null and avaluo_partes_construccion is null
                                         then null
                                         else coalesce(avaluo_partes_terreno, 0) + coalesce(avaluo_partes_construccion, 0)
                                    end),
    avaluo_terreno decimal(20,0) as (avaluo_lineas_terreno + coalesce(avaluo_partes_terreno, 0)),
    avaluo_construccion decimal(20,0) as (avaluo_lineas_construccion + coalesce(avaluo_partes_construccion, 0)),
    avaluo decimal(20,0) as (coalesce(avaluo_ext, avaluo_calc)),

    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_exencion_factores (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    cod_exencion varchar(5) not null,
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6),
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento decimal(20,0),
    foreign key fk_pefs_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

alter table av30_simulacion.predio_exencion_factores add index idx_pef(id_proceso, rol);

create table av30_simulacion.predio_exencion_factor (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_exencion varchar(5) not null,
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6) not null,
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento decimal(20,0),
    primary key (id_proceso, rol),
    foreign key fk_pefa_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.predio_exencion_lineas (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,

    avaluo decimal(20,0) not null,
    cod_exencion varchar(5) not null,
    factor_exencion decimal(10,6),
    avaluo_exento decimal(20,0) as (
        factor_exencion * avaluo),
    primary key (id_proceso, rol, tipo, num_linea),
    foreign key fk_pels_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.predio_exencion_linea (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol),
    foreign key fk_peli_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.predio_exencion_comuna (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_comuna varchar(5) not null,
    cod_destino varchar(5),
    tasa decimal(5,3) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_exencion_factor_dfl2_500 (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    factor decimal(10,8) not null,
    primary key (id_proceso, rol),
    foreign key fk_dfl5_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.predio_exencion_destino (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_destino varchar(5) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol, cod_destino),
    foreign key fk_pede_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.predio_exencion_partes (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol),
    foreign key fk_pehi_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.predio_exencion_plena (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol),
    foreign key fk_pepl_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.predio_avaluo_exento (
    id_proceso mediumint not null,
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

    primary key (id_proceso, rol),
    foreign key fk_pave_pred(id_proceso, rol) references av30_simulacion.predio(id_proceso, rol)
);

create table av30_simulacion.exenciones_y_tasas (
    id_proceso mediumint not null,

    -- valores destino habitacional
    exencion_habitacional decimal(20),          -- se calcula si requerido (si no, param), crece con avaluo
    monto_cambio_tasa decimal(20),              -- se calcula si requerido (si no, param), crece con avaluo
    tasa_habitacional_tramo1 decimal(5,3),      -- param
    tasa_habitacional_tramo2 decimal(5,3),      -- param

    -- valores destinos no habitacionales
    tasa_no_habitacional decimal(5,3),          -- param

    -- valores serie agricola
    exencion_agricola decimal(20),              -- param
    tasa_agricola decimal(5,3),                 -- param

    -- columnas necesarias para calcular aquellas que crecen con el avaluo
    avaluo_habitacional_vigente decimal(20),    -- se calcula si requerido
    avaluo_habitacional_simulacion decimal(20), -- se calcula si requerido
    variacion_avaluo_habitacional decimal(5,2), -- se calcula si requerido
    exencion_habitacional_vigente decimal(20),  -- parametro (TODO: despues tomar de configuracion)
    monto_cambio_tasa_vigente decimal(20),      -- parametro (TODO: despues tomar de configuracion)
    foreign key fk_exta_proc(id_proceso) references av30_proceso.proceso(id)
        on delete cascade,
    primary key (id_proceso)
);

-- proceso de conjunto de predios

create table av30_simulacion.cp_conjunto_predios (
    id mediumint not null auto_increment,
    id_catastro mediumint not null,
    descripcion varchar(100),
    fecha_creacion datetime default current_timestamp,
    foreign key fk_copr_ctst(id_catastro) 
        references av30_catastro.catastro(id),
    primary key (id)
);

create table av30_simulacion.cp_predio (
    id_conjunto_predios mediumint not null,
    rol varchar(15) not null,
    foreign key fk_cppr_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade,
    primary key (id_conjunto_predios, rol)
);


/*
create table av30_simulacion.muestra_usada (
    rol varchar(15) not null,
    tipo_muestra varchar(1) not null,
    valor decimal(20,4) not null,
    primary key (rol)
);
*/

create table av30_simulacion.proceso_opt_factor_pisos (
    id int not null auto_increment,
    descripcion varchar(100),
    id_conjunto_predios mediumint not null,
    foreign key fk_pofp_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade,
    primary key (id)
);

create table av30_simulacion.iter_tune (
    id int not null auto_increment,
    num_pisos int not null,
    id_proceso_opt_factor_pisos int not null,
    id_conjunto_predios mediumint not null,
    num_iteraciones int not null,
    foreign key fk_ittu_pofp(id_proceso_opt_factor_pisos) 
        references av30_simulacion.proceso_opt_factor_pisos(id)
        on delete cascade,
    foreign key fk_ittu_copr(id_conjunto_predios) 
        references av30_simulacion.cp_conjunto_predios(id)
        on delete cascade,
    primary key (id)
);

create table av30_simulacion.iter_tune_param (
    id_proceso int not null,
    id_iter_tune int not null,
    iteracion int not null,
    factor1 decimal(5,2) not null,
    factor2 decimal(5,2) not null,
    factor3 decimal(5,2) not null,
    factor4 decimal(5,2) not null,
    factor5 decimal(5,2) not null,
    diferencia_valor_esperado decimal(20,4),
    num_predios_avaluo_cercano int,
    es_optimo decimal(1),
    foreign key fk_itpa_ittu(id_iter_tune) 
        references av30_simulacion.iter_tune(id)
        on delete cascade,
    primary key (id_proceso)
);

create table av30_simulacion.iter_tune_param_predio (
    id_proceso int not null,
    rol varchar(15) not null,
    avaluo_muestra decimal(20,4),
    avaluo_simulacion decimal(20,4),
    diferencia_avaluo decimal(20,4) as (avaluo_simulacion - 0.6 * avaluo_muestra),
    foreign key fk_itpp_itpa(id_proceso) 
        references av30_simulacion.iter_tune_param(id_proceso)
        on delete cascade,
    primary key (id_proceso, rol)
);

-- predios a considerar en la prueba
create table prueba (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    nombre varchar(50) not null,
    descripcion varchar(100),
    primary key (id_proceso, rol, nombre)
);

/*
-- create foreign keys

alter table predio 
 add constraint fk_precmn
    foreign key (cod_comuna) 
    references comuna (cod_comuna) 
    on delete no action on update no action;

alter table predio
 add constraint fk_predes
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table predio
 add constraint fk_preeac
    foreign key (eac_base) 
    references eac (eac) 
    on delete no action on update no action;

alter table predio
 add constraint fk_peaexn_exencion1
    foreign key (cod_exencion1) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

alter table predio
 add constraint fk_peaexn_exencion2
    foreign key (cod_exencion2) 
    references exencion (cod_exencion) 
    on delete no action on update no action;

-- TODO: agregar FKs hacia tabla proceso
-- TODO: agregar FKs en predio, etc.
*/
