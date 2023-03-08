use avaluo30;

-- drop tables
drop table if exists avaluo30.bien_comun cascade;
drop table if exists avaluo30.cat_giro_cuota cascade;
drop table if exists avaluo30.cat_giro cascade;
drop table if exists avaluo30.cat_linea cascade;
drop table if exists avaluo30.cat_predio cascade;

-- create tables

create table bien_comun (
    id_proceso mediumint not null default -1,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (id_proceso, rol_predio, rol_bien_comun)
);

alter table bien_comun add index idx_biencm_predio(id_proceso, rol_predio);

create table cat_giro (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp

    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    cuota_sin_alza_gradual decimal(20,0) not null,

    primary key (id_proceso, rol)
);

create table cat_giro_cuota (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    num_cuota mediumint not null,

    contribucion_neta decimal(20,0),
    sobretasa decimal(20,0),
    adicional decimal(20,0),         -- sobretasa adicional, 0.025%
    cuota_pago decimal(20,0),

    primary key (id_proceso, rol, num_cuota)
);

create table cat_linea (
    id_proceso mediumint not null default -1,
    eac_base varchar(10) not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    cod_ah varchar(6),
    cod_destino_predio varchar(5),
    cod_destino varchar(5),
    
    cod_clase varchar(5),
    calidad decimal(2,0),

    superficie decimal(11,2),
    numero_piso decimal(3,0),
    frente decimal(8,2),
    fondo_ext decimal(9,0),
    
    cod_excepcion_catastro varchar(5),
    cod_excepcion_ext varchar(5),
    cod_condicion varchar(5),
    factor_otros decimal(6,2),
    
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table cat_linea
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    add fondo_calc decimal(9,0) as (case when frente is null then null
                                         when tipo in ('TA', 'TN') and frente > 0 then greatest(superficie / frente, 1) 
                                         else 0 
                                    end),
    add fondo decimal(9,0) as (coalesce(fondo_ext, fondo_calc)),
    add cuoc_frente_fondo decimal(8,3) as (case when tipo in ('TA', 'TN') and fondo > 0 then frente / fondo else 0 end),
    add cod_excepcion varchar(5) as (coalesce(cod_excepcion_ext, cod_excepcion_catastro));

alter table cat_linea add index idx_linea_cmn(id_proceso, cod_comuna);
alter table cat_linea add index idx_linea_cmncnp(id_proceso, cod_comuna_cnp);

create table cat_predio (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    rol_padre varchar(15),
    num_partes mediumint,
    direccion varchar(100),
    propietario varchar(100),
    direccion_postal varchar(100),
    cod_comuna_postal varchar(5),
    cod_postal varchar(5),
    rut_propietario varchar(20),
    distancia_camino mediumint,
    eac_base varchar(10) not null,
    tipo varchar(5) not null, -- tipo in ('BC','PA','PL','RI','RP')) comment 'BC (bien comun), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    tipo_sne varchar(5),
    tipo_camino varchar(25),
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    superficie decimal(10,0) not null,
    superficie_terreno decimal(10,0), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion decimal(10,0), -- suma de superficie de lineas de construccion
    superficie_partes decimal(10,0), -- suma de superficie de partes (en predios compuestos)
    volumen_construccion decimal(10,0), -- suma de volumen de lineas de construccion
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    factor_exencion1 decimal(10,6),
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    factor_exencion2 decimal(10,6),
    otro varchar(4),
    
    -- datos de avaluo para catastro
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    avaluo_global decimal(20,0),
    avaluo decimal(20,0),
    avaluo_exento decimal(20,0),

    anulacion_sobretasa varchar(5),
    tipo_abandono varchar(5),
    inicio_sobretasa decimal(5,0),
    fin_periodo decimal(5,0),

    primary key (id_proceso, rol)
);

alter table cat_predio
    drop column cod_comuna_cnp,
    drop column manzana_cnp,
    drop column num_predio_cnp,
    drop column rol_actual,
    drop column rut_propietario_num,
    drop column rut_propietario_dv,
    drop column factor_exencion,
    drop column cod_exencion,
    drop column ano_exencion,
    drop column es_sne
;

alter table cat_predio
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add rol_actual varchar(15) as (concat(cod_comuna, manzana, num_predio)),
    add rut_propietario_num varchar(20) as (left(rut_propietario, length(rut_propietario) - 2)),
    add rut_propietario_dv varchar(1) as (case when trim(rut_propietario) = '-' then ' ' else right(rut_propietario, 1) end),
    add superficie_agregada decimal(10,0) as (coalesce(superficie_partes, superficie_terreno, superficie)),
    add factor_exencion decimal(10,6) as (
        greatest(factor_exencion1, factor_exencion2)),
    add cod_exencion varchar(5) as (
        case factor_exencion
             when 0 then null
             when factor_exencion1 then cod_exencion1
             when factor_exencion2 then cod_exencion2
             else null
        end),
    add ano_exencion decimal(4,0) as (
        case factor_exencion
             when 0 then null
             when factor_exencion1 then ano_exencion1
             when factor_exencion2 then ano_exencion2
             else null
        end),
    add es_sne decimal(1,0) as (case when tipo_sne in ('PA', 'PL', 'SNE') then 1 else 0 end)
;

alter table cat_predio add index idx_predio_cmn(id_proceso, cod_comuna);
alter table cat_predio add index idx_predio_mnz(id_proceso, cod_comuna, manzana);
alter table cat_predio add index idx_predio_padre(id_proceso, rol_padre);
alter table cat_predio add index idx_predio_rolact(id_proceso, rol_actual);
alter table cat_predio add index idx_predio_cmncnp(id_proceso, cod_comuna_cnp);
alter table cat_predio add index idx_predio_tipcmn(id_proceso, tipo, cod_comuna_cnp);
-- tal vez se pueda eliminar idx_predio_cmncnp, no me queda claro que se este usando
