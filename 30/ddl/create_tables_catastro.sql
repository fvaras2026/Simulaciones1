use av30_catastro;

-- drop tables
/*
drop table if exists av30_catastro.bien_comun cascade;
drop table if exists av30_catastro.cuota cascade;
drop table if exists av30_catastro.cuota_sag cascade;
drop table if exists av30_catastro.catastro_cuota cascade;
drop table if exists av30_catastro.catastro_cuota_sag cascade;
drop table if exists av30_catastro.linea cascade;
drop table if exists av30_catastro.predio_exencion cascade;
drop table if exists av30_catastro.predio cascade;
drop table if exists av30_catastro.catastro cascade;
*/

-- create tables

-- -----------------------------------------------------------------------------
-- 1. tabla catastro y tablas hijas

create table av30_catastro.catastro (
    id mediumint not null auto_increment,
    fecha_catastro datetime not null,
    fecha_creacion datetime not null,
    eac varchar(10) not null, -- EAC que se generara al simular utilizando este catastro
    tipo varchar(10),
    activo decimal(1,0),
    nombre varchar(100),
    primary key (id)
);

create table av30_catastro.bien_comun (
    id_catastro mediumint not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (id_catastro, rol_predio, rol_bien_comun)
);

alter table av30_catastro.bien_comun add index idx_biecmn_predio(id_catastro, rol_predio);
alter table av30_catastro.bien_comun add index idx_biecmn_biecmn(id_catastro, rol_bien_comun);

create table av30_catastro.linea (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    cod_destino_predio varchar(5),
    cod_destino varchar(5),
    superficie decimal(11,2),
    cod_exencion varchar(5),

    -- datos linea construccion    
    ano_construccion decimal(4,0),
    cod_clase varchar(5),     -- usado tambien por lineas de suelo
    cod_clase_bak varchar(5), -- respaldo antes de modificacion
    calidad decimal(2,0),
    numero_piso decimal(3,0), -- parece no estar usandose
    cod_condicion varchar(5),

    -- datos linea suelo
    sector varchar(3),
    sector_bak varchar(3),   -- sector antes de modificacion
    -- cod_clase varchar(5), -- definido para linea construcion

    -- datos linea terreno
    cod_ah varchar(6),
    frente decimal(8,2),
    fondo_ext decimal(9,0),
    cod_excepcion varchar(5),
    
    -- factores terreno
    factor_altura decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),

    -- factores suelo
    factor_rebaja_camino decimal(5,2),

    -- factores construccion
    factor_comuna decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),

    avaluo decimal(20,0),
    
    primary key (id_catastro, rol, tipo, num_linea)
);

alter table av30_catastro.linea
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    -- add tipo_suelo decimal(1,0) as (case when tipo = 'SL' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    add tipo_suelo decimal(1,0) as (tipo_terreno), 
    add fondo_calc decimal(9,0) as (case when frente is null then null
                                         when tipo in ('TA', 'TN') and frente > 0 then greatest(superficie / frente, 1) 
                                         else 0 
                                    end),
    add fondo decimal(9,0) as (coalesce(fondo_ext, fondo_calc)),
    add cuoc_frente_fondo decimal(8,3) as (case when tipo in ('TA', 'TN') and fondo > 0 then frente / fondo else 0 end);

alter table av30_catastro.linea add index idx_lin_cmncnp(id_catastro, cod_comuna_cnp);

create table av30_catastro.predio (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    rol_padre varchar(15),
    direccion varchar(100),
    propietario varchar(100),
    direccion_postal varchar(100),
    cod_comuna_postal varchar(5),
    cod_postal varchar(5),
    rut_propietario varchar(20),
    eac_base varchar(10) not null,
    tipo varchar(5) not null, -- tipo in ('BC','PA','PL','RI','RP')) comment 'BC (bien comun), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    tipo_bak varchar(5),
    tipo_sne varchar(5),
    tipo_camino varchar(5),
    distancia_a_camino decimal(10,2),
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    superficie decimal(12,2) not null,
    superficie_terreno decimal(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion decimal(12,2), -- suma de superficie de lineas de construccion
    superficie_partes decimal(12,2), -- suma de superficie de partes (en predios compuestos)
    volumen_construccion decimal(12,2), -- suma de volumen de lineas de construccion
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    otro varchar(4),

    /* no corresponde a catastro, factor exencion elegido depende de EAC, por vencimiento
    cod_exencion varchar(5),
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6)
    */

    -- datos de avaluo para catastro
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    avaluo_global decimal(20,0),
    avaluo_agroindustrial decimal(20,0),
    avaluo_casa_patronal decimal(20,0),
    avaluo_obras_complementarias decimal(20,0),
    avaluo_redondeo decimal(20,0),
    avaluo decimal(20,0),
    avaluo_exento_dw decimal(20,0),       -- avaluo exento registrado en DW
    moneda_avaluo_exento_dw decimal(5,0), -- moneda en que esta expresado el avaluo exento en DW
    avaluo_exento decimal(20,0),          -- avaluo exento estandarizado a moneda EAC

    anulacion_sobretasa varchar(5),
    tipo_abandono varchar(5),
    inicio_sobretasa decimal(5,0),
    fin_periodo decimal(5,0),

    eliminado decimal(1),
    fecha_eliminacion date,

    primary key (id_catastro, rol)
);

alter table av30_catastro.predio
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add rol_actual varchar(15) as (concat(cod_comuna, manzana, num_predio)),
    add rut_propietario_num varchar(20) as (left(rut_propietario, length(rut_propietario) - 2)),
    add rut_propietario_dv varchar(1) as (case when trim(rut_propietario) = '-' then ' ' else right(rut_propietario, 1) end),
    add superficie_agregada decimal(12,2) as (coalesce(superficie_partes, superficie_terreno, superficie)),
    add es_sne decimal(1,0) as (case when tipo_sne in ('PA', 'PL', 'SNE') then 1 else 0 end),
    add tipo_sne_carta decimal(1) as (
        case coalesce(tipo_sne, '_')
             when 'SNE' then 1
             when 'PA'  then 2
             when 'PL'  then 3
             else            0
        end);

alter table av30_catastro.predio add index idx_prd_cmn(id_catastro, cod_comuna);
alter table av30_catastro.predio add index idx_prd_mnz(id_catastro, cod_comuna, manzana);
alter table av30_catastro.predio add index idx_prd_padre(id_catastro, rol_padre);
alter table av30_catastro.predio add index idx_prd_rolact(id_catastro, rol_actual);
alter table av30_catastro.predio add index idx_prd_cmncnp(id_catastro, cod_comuna_cnp);
alter table av30_catastro.predio add index idx_prd_tipcmn(id_catastro, tipo, cod_comuna_cnp);
alter table av30_catastro.predio add index idx_prd_pis(id_catastro, piso_maximo);
-- tal vez se pueda eliminar idx_prd_cmncnp, no me queda claro que se este usando

-- necesario para queries que van a eac_base, para obtener el IPC (por ej, calcula_cuota_base)
alter table av30_catastro.predio add index idx_prd_eab(eac_base);

create table av30_catastro.predio_exencion (
    id_catastro mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    numero mediumint not null,
    cod_exencion varchar(5),
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6),
    primary key (id_catastro, rol, numero)
);

alter table av30_catastro.predio_exencion add index idx_pex(id_catastro, rol);

-- -----------------------------------------------------------------------------
-- 2. cuotas vigentes

create table av30_catastro.catastro_cuota_sag (
    id mediumint not null auto_increment,
    id_catastro mediumint not null,
    fecha_creacion datetime not null,
    moneda decimal(5,0) not null,           -- moneda de cuotas SAG (parece coincidir con moneda EAC...)
    exencion_plenos_derechos decimal(20,0), -- monto exencion plenos derechos -- confirmar moneda!
    nombre varchar(100),
    activo decimal(1,0) not null,
    primary key (id)
);

-- datos de catastro llevados a moneda EAC de procesamiento
-- (ojo, lo que esta cargado en tabla giro viene desde el DW, (tal vez no, eso es solo para cuota?)
--  revisar situacion en casos con avaluo exento en diferentes monedas)
-- create table av30_catastro.predio_avaluo_ajust (
create table av30_catastro.cuota_sag (
    id_catastro_cuota_sag mediumint not null,
    rol varchar(15) not null, -- rol cnp
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0),
    cuota_sin_alza_gradual decimal(20,0),
    primary key (id_catastro_cuota_sag, rol)
);

-- -----------------------------------------------------------------------------
-- 3. tabla catastro_cuotas y tablas hijas

create table av30_catastro.catastro_cuota (
    id mediumint not null auto_increment,
    id_catastro mediumint not null,
    fecha_creacion datetime not null,
    moneda_original decimal(5,0) not null, -- semestre moneda recibida desde DW
    moneda decimal(5,0) not null,          -- semestre moneda utilizada para cuotas
    nombre varchar(100),
    activo decimal(1,0) not null,
    primary key (id)
);

create table av30_catastro.cuota (
    id_catastro_cuota mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    num_cuota mediumint not null,
    neta decimal(20,0),
    sobretasa decimal(20,0),
    adicional decimal(20,0),         -- sobretasa adicional, 0.025%
    total decimal(20,0),
    primary key (id_catastro_cuota, rol, num_cuota)
);

/*
-- 06 feb 2026:
-- TODO: reemplazar catastro_cuota y catastro_cuota_sag por una sola tabla,
--       a la que apuntaran las tablas de cuotas totales
--       y de cuotas netas sin beneficio,
--       ademas se registrara el monto de exencion plena utilizado
--       en el recalculo de avaluo exento
create table av30_catastro.catastro_cuotas (
    id mediumint not null auto_increment,
    id_catastro mediumint not null,
    fecha_creacion datetime not null,
    moneda_original decimal(5,0) not null, -- semestre moneda recibida desde DW
    moneda decimal(5,0) not null,          -- semestre moneda utilizada para cuotas
                                           -- TODO: revisar si en cuotas sin beneficio
                                           --       se usa esta moneda o moneda EAC
    nombre varchar(100),
    activo decimal(1,0) not null,
    monto_exencion_plena decimal(20,0),    -- monto exencion plena, en moneda de cuotas
    primary key (id)
);

-- 06 feb 2026: las tablas de cuotas cambian de la siguiente forma:
create table av30_catastro.cuota (
    id_catastro_cuotas mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    id_catastro mediumint not null,
    num_cuota mediumint not null,
    neta decimal(20,0),
    sobretasa decimal(20,0),
    adicional decimal(20,0),         -- sobretasa adicional, 0.025%
    total decimal(20,0),
    primary key (id_catastro_cuotas, rol, num_cuota)
);

-- FKs a catastro, id_catastro_cuotas y predio: ...

create table av30_catastro.cuota_neta_sin_benef (
    id_catastro_cuotas mediumint not null,
    rol varchar(15) not null, -- rol cnp
    id_catastro mediumint not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0),
    cuota_sin_alza_gradual decimal(20,0),
    primary key (id_catastro_cuotas, rol)
);

-- FKs a catastro, id_catastro_cuotas y predio: ...

*/

-- -----------------------------------------------------------------------------
-- 4. otras tablas, no dependen del catastro

create table av30_catastro.direccion (
    rol varchar(15) not null, -- rol cnp
    direccion varchar(100),
    primary key (rol)
);

create table av30_catastro.propietario (
    rol varchar(15) not null, -- rol cnp
    propietario varchar(100),
    primary key (rol)
);

create table av30_catastro.muestra (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    primary key (id_catastro, rol)
);

-- -----------------------------------------------------------------------------
-- 5. foreign keys

alter table av30_catastro.catastro
    add foreign key fk_cata_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_catastro.predio
    add foreign key fk_pred_cata (id_catastro)
        references av30_catastro.catastro (id)
        on delete cascade;

alter table av30_catastro.predio
    add foreign key fk_pred_eac (eac_base)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_catastro.bien_comun
    add foreign key fk_bbcc_pred (id_catastro, rol_predio)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro.bien_comun
    add foreign key fk_bbcc_bien (id_catastro, rol_bien_comun)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro.linea
    add foreign key fk_line_pred (id_catastro, rol)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro.predio_exencion
    add foreign key fk_prex_pred (id_catastro, rol)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro.catastro_cuota
    add foreign key fk_ccuo_cata (id_catastro)
        references av30_catastro.catastro (id)
        on delete cascade;

alter table av30_catastro.catastro_cuota_sag
    add foreign key fk_ccus_cata (id_catastro)
        references av30_catastro.catastro (id)
        on delete cascade;

alter table av30_catastro.cuota
    add foreign key fk_cuot_ccuo (id_catastro_cuota)
        references av30_catastro.catastro_cuota (id)
        on delete cascade;

alter table av30_catastro.cuota_sag
    add foreign key fk_cuos_ccus (id_catastro_cuota_sag)
        references av30_catastro.catastro_cuota_sag (id)
        on delete cascade;
