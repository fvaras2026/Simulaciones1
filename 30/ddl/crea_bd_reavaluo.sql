create database av30_catastro;
create database av30_catastro_ext;
create database av30_general;
create database av30_muestras;
create database av30_param_construccion;
create database av30_param_giro;
create database av30_param_predio;
create database av30_param_suelo;
create database av30_param_terreno;
create database av30_proceso;
create database av30_result;
create database av30_simulacion;
create database av30_simulacion_ext;
create database av30_stage;
create database avaluo30;

-- 1. av30_catastro:

create table av30_catastro.catastro (
    id mediumint not null auto_increment,
    fecha_catastro datetime not null,
    fecha_creacion datetime not null,
    eac varchar(10) not null, 
    tipo varchar(10),
    activo decimal(1,0),
    nombre varchar(100),
    primary key (id)
);

create table av30_catastro.bien_comun (
    id_catastro mediumint not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    num_bien_comun mediumint, -- 1 o 2 (mientras esto no cambie)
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
    calidad decimal(2,0),
    numero_piso decimal(3,0), -- parece no estar usandose
    cod_condicion varchar(5),
    -- datos linea suelo
    sector varchar(3),
    -- datos linea terreno
    cod_ah varchar(6),
    frente decimal(8,2),
    fondo_ext decimal(9,0),
    cod_excepcion varchar(5),
    -- factores terreno
    factor_ah decimal(5,2),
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
    tipo varchar(5) not null, -- tipo in ('BC','PA','PL','RI','RP'))
    tipo_bak varchar(5),
    tipo_sne varchar(5),
    tipo_camino varchar(5),
    distancia_a_camino decimal(10,2),
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    cod_ubicacion varchar(5),
    superficie decimal(12,2) not null,
    superficie_terreno decimal(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion decimal(12,2), -- suma de superficie de lineas de construccion
    superficie_partes decimal(12,2), -- suma de superficie de partes (en predios compuestos)
    volumen_construccion decimal(12,2), -- suma de volumen de lineas de construccion
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    otro varchar(4),
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    avaluo_global decimal(20,0),
    avaluo_agroindustrial decimal(20,0),
    avaluo_casa_patronal decimal(20,0),
    avaluo_obras_complementarias decimal(20,0),
    avaluo_redondeo decimal(20,0),
    avaluo decimal(20,0),
    avaluo_exento_dw decimal(20,0),       -- avaluo exento registrado en DW
    moneda_avaluo_exento_dw decimal(5,0), -- moneda de avaluo exento en DW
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

-- 1.2. cuotas vigentes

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

-- 1.3. tabla catastro_cuotas y tablas hijas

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

-- 1.4. otras tablas, no dependen del catastro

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

-- 2. av30_catastro_ext: tablas auxiliares para calculos, no dependen de un catastro en particular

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

-- usado en avaluo construccion ml
create table av30_catastro_ext.unidades_bc (
    id_catastro mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_unidades int not null,
    primary key (id_catastro, rol)
);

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

-- 3. av30_general:

delimiter //

create 
-- definer = jnavarro 
function av30_general.nombre_moneda(
    moneda int
) returns varchar(6) deterministic
begin
    return concat(cast((moneda div 10) as char(4)), '/', cast((moneda mod 10) as char(1)));
end;
//

delimiter ;

create table av30_general.cambio_moneda (
    moneda1 decimal(5,0) not null,
    moneda1_nombre varchar(6) as (concat(cast((moneda1 div 10) as char(4)), '/', cast((moneda1 mod 10) as char(1)))),
    moneda2 decimal(5,0) not null,
    moneda2_nombre varchar(6) as (concat(cast((moneda2 div 10) as char(4)), '/', cast((moneda2 mod 10) as char(1)))),
    factor_actualizacion decimal(7,6) not null,
    primary key (moneda1, moneda2)
);

create table av30_general.caso_excepcional (
    codigo varchar(5) not null,
    nombre varchar(500) not null,
    factor decimal(4,2) not null,
    usa_factor_reportado decimal(1,0),
    primary key (codigo)
);

create table av30_general.clase_definicion (
    cod_clase varchar(5) not null,
    descripcion varchar(100) not null,
    tipo varchar(4) not null check (tipo in ('GALP','OBCI','OBCO','COTR')),
    unidad varchar(2) not null check (unidad in ('m2','m3')),
    primary key (cod_clase)
);

create table av30_general.comuna (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    cod_direccion_regional varchar(5) not null,
    primary key (codigo)
);

create table av30_general.condicion_construccion (
    codigo varchar(5) not null,
    nombre varchar(50),
    factor decimal(4,2) not null,
    primary key (codigo)
);

create table av30_general.destino (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    primary key (codigo)
);

create table av30_general.direccion_regional (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    orden decimal(2),
    primary key (codigo)
);

create table av30_general.rol_cambio_comuna (
    rol_cnp varchar(15) not null,
    cod_comuna_cnp varchar(5) not null,
    manzana_cnp varchar(5) not null,
    num_predio_cnp varchar(5) not null,
    rol_actual varchar(15) not null,
    cod_comuna_actual varchar(5) not null,
    manzana_actual varchar(5) not null,
    num_predio_actual varchar(5) not null,
    primary key (rol_cnp)
);

alter table av30_general.rol_cambio_comuna add index idx_rcc_ractual(rol_actual);
alter table av30_general.rol_cambio_comuna add index idx_rcc_rcnp(cod_comuna_cnp, manzana_cnp, num_predio_cnp);

create table av30_general.tipo_camino (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    primary key (codigo)
);

create table av30_general.tipo_carta (
    serie varchar(1) not null,
    es_futuro decimal(1,0) not null,
    es_afecto_simulacion decimal(1,0) not null,
    es_afecto_vigente decimal(1,0),
    alza_gradual_simulacion decimal(1,0),
    tipo_carta varchar(2) not null,
    unique (serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion)
);

insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion,                          tipo_carta) values('N', 0, 0, 0,    '01');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion,                          tipo_carta) values('N', 0, 1, 0,    '02');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('N', 1,    0,    '03');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('N', 0,    1, 0, '04');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('N', 0,    1, 1, '05');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('N', 1,    1,    '06');

insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 0,    0,    '01');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 0, 1, 0, '02');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 0, 1, 1, '03');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 1, 1, 0, '04');
insert into av30_general.tipo_carta(serie, es_futuro, es_afecto_vigente, es_afecto_simulacion, alza_gradual_simulacion, tipo_carta) values('A', 0, 1, 1, 1, '05');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 1,    0,    '06');
insert into av30_general.tipo_carta(serie, es_futuro,                    es_afecto_simulacion,                          tipo_carta) values('A', 1,    1,    '07');

create table av30_general.uf (
    semestre decimal(5,0) not null,
    fecha date,
    valor decimal(10,2) not null,
    primary key (semestre)
);

-- 4. av30_proceso:

create table av30_proceso.serie (
    codigo varchar(1) not null check (codigo in ('A','N')),
    detalle varchar(10) not null, -- completa (opcionalmente) la llave: SNE, etc.
    nombre varchar(100),
    num_cuotas mediumint not null, -- # cuotas semestrales
    procesa_suelo decimal(1,0) not null,
    procesa_terreno decimal(1,0) not null,
    incluye_sobretasa decimal(1,0) not null,
    incluye_adicional_025 decimal(1,0) not null,
    primary key (codigo, detalle)
);

create table av30_proceso.eac (
    eac varchar(10) not null,
    eac_negocio varchar(10) not null,
    eac_base varchar(10),
    serie varchar(1) not null check (serie in ('A','N')),
    detalle varchar(10),
    ano decimal(4,0) not null,
    descripcion varchar(100),
    moneda decimal(5,0) /* not null */,  -- semestre moneda: 20231, ...
    max_incremento_cuota_1 decimal(3,2),
    max_incremento_cuota_n decimal(3,2),
    procesa_solo_sne decimal(1,0) not null default 0,
    primary key (eac)
);

create table av30_proceso.coeficiente (
    coeficiente varchar(5) not null,
    serie varchar(1) not null,
    detalle varchar(10) not null,
    tipo varchar(1) not null, -- 'T', 'C', 'P' (terreno, construccion, predio)
    vers varchar(10) not null,
    nombre_coeficiente varchar(100),
    ano_inicio decimal(4),
    ano_fin decimal(4),
    primary key (coeficiente, serie, detalle, vers)
);

create table av30_proceso.tasas_eac (
    eac varchar(10) not null,
    cod_destino varchar(5) not null,
    avaluo_desde decimal(20,0) not null,
    avaluo_hasta decimal(20,0),
    tasa decimal(5,3) not null,
    primary key (eac, cod_destino, avaluo_desde)
);

create table av30_proceso.valor_terreno_eac (
    eac varchar(10) not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    valor decimal(20,4) not null,
    primary key (eac, cod_comuna, cod_ah)
);

create table av30_proceso.valor_construccion_eac (
    eac varchar(10) not null,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor decimal(20,4) not null,
    primary key (eac, cod_clase, calidad)
);

create table av30_proceso.param_proceso (
    id mediumint not null auto_increment,
    nombre varchar(100),
    eac varchar(10) not null,
    es_simulacion0 decimal(1,0) not null default 0,
    factor_terreno decimal(6,4) not null default 1,
    factor_construccion decimal(6,4) not null default 1,
    ano_proceso decimal(4,0),
    ano_depreciacion decimal(4,0),
    moneda_simulacion decimal(5,0) not null,      -- semestre de la moneda a utilizar: 20231, ...
    beneficio_casa_patronal decimal(20,0),
    moneda_beneficio_casa_patronal decimal(5,0),  -- si null, -> moneda EAC
    monto_exencion_vigente decimal(20,0),         -- usado para calcular monto_exencion si este ultimo no se indica,
                                                  -- con crecimiento proporcional al avaluo (moneda: EAC vigente)
    monto_exencion decimal(20,0),                 -- si null, se calcula monto de exencion con regla de crecimiento proporcional con avaluo
    moneda_monto_exencion decimal(5,0),           -- si null, -> moneda EAC
    monto_cambio_tasa_vigente decimal(20,0),      -- usado para calcular monto_cambio_tasa si este ultimo no se indica,
                                                  -- con crecimiento proporcional al avaluo (moneda: EAC vigente)
    monto_cambio_tasa decimal(20,0),              -- si null, se calcula monto de tasa baja con regla de crecimiento proporcional con avaluo (TODO: revisar!)
    moneda_monto_cambio_tasa decimal(5,0),        -- si null, -> moneda EAC
    exencion_plenos_derechos decimal(20,0),
    moneda_exencion_plenos_derechos decimal(5,0), -- si null, -> moneda EAC
    tasa_agricola decimal(5,3),
    tasa_habitacional_tramo1 decimal(5,3),
    tasa_habitacional_tramo2 decimal(5,3),
    tasa_no_habitacional decimal(5,3),
    cuota_vigente_minima decimal(8,0),
    moneda_cuota_vigente_minima decimal(5,0),     -- si null, -> moneda simulacion
    cuota_base_minima decimal(8,0) not null,
    moneda_cuota_base_minima decimal(5,0),        -- si null, -> moneda simulacion
    usa_datos_catastro decimal(1,0) not null default 0,
    exponente_calculo_coef_superficie decimal(15,10),
    min_coef_superficie decimal(5,2),
    calcula_monto_exencion decimal(1,0) not null default 0,
    primary key (id)
);

create table av30_proceso.param_compuesto (
    id mediumint not null auto_increment,
    nombre varchar(50) not null,
    fecha_creacion datetime not null,
    eac varchar(10) not null,
    id_ref mediumint,
    activo decimal(1,0) not null default 1,
    descripcion varchar(100),
    -- informacion particular para ciertos parametros
    tipo_moneda_montos varchar(5), -- '$', 'UF', o algun otro, por el momento solo soportamos '$'
    moneda_montos decimal(5,0),    -- semestre moneda, si tipo_moneda_montos = '$'
    primary key (id)
);

create table av30_proceso.proceso (
    id mediumint not null auto_increment,
    eac varchar(10) not null,
    simulacion decimal(5,1) not null default -1,
    -- id catastro asociado
    id_catastro mediumint not null,
    -- id simulacion avaluo, en caso que se trate de una simulacion de tasas de contribuciones
    id_avaluo mediumint not null,
    id_param_proceso mediumint not null,
    rol varchar(15),
    cod_comuna varchar(5),
    id_conjunto_predios mediumint,
    tipo varchar(50) not null,
    es_final decimal(1,0) not null,
    descripcion varchar(100) not null,
    fecha_insert datetime not null default (concat(curdate(), ' ', curtime())),
    fecha_proceso datetime not null,
    finalizado decimal(1,0),
    eliminado decimal(1,0),
    tasa1 decimal(5,3),
    tasa2 decimal(5,3),
    usa_ml_construccion decimal(1),
    -- parametros proceso
    id_param_factor_avaluo_global mediumint,       -- factores avaluo global, por EAC base
    -- parametros suelo (agricola)
    id_param_factor_distancia_camino mediumint,    -- factor distancia camino, por comuna, tipo camino y distancia a camino
    id_param_valor_suelo mediumint,                -- valores de suelo por comuna, sector y clase
    -- parametros terreno (no agricola)
    id_param_datos_terreno_predio mediumint,       -- datos de terreno a nivel de predio
    id_param_datos_terreno_linea mediumint,        -- datos de terreno a nivel de linea
    id_param_factor_altura mediumint,              -- factor de altura, por comuna, area homogenea, y tramo de piso
    id_param_factor_frente_fondo mediumint,        -- factor frente-fondo, por rango de cuociente
    id_param_factor_superficie mediumint,          -- factor de superficie, por comuna, area homogenea, y tramo de superficie
    id_param_frente mediumint,                     -- frente de terreno
    id_param_valor_terreno mediumint,              -- valores de terreno por comuna y area homogenea
    -- parametros construccion
    id_param_coef_construccion_ml mediumint,       -- factor comercial, a nivel de predio/linea
    id_param_factor_comercial mediumint,           -- factor comercial, a nivel de predio/linea
    id_param_factor_construccion mediumint,        -- factor construccion, por comuna
    id_param_factor_construccion_altura mediumint, -- factor construccion, tramos de pisos por clase y calidad
    id_param_factor_depreciacion mediumint,        -- factor depreciacion, por clase de construccion
    id_param_sin_coef_altura mediumint,            -- predios sin factor pisos
    id_param_valor_construccion mediumint,         -- valores de construccion por clase y calidad
    -- parametros predio
    id_param_damnificado mediumint,                -- predios damnificados
    id_param_dfl2 mediumint,                       -- predios DFL/2
    id_param_exencion mediumint,                   -- exenciones
    id_param_sne mediumint,                        -- predios SNE
    id_param_tipo_sne_carta mediumint,             -- modificacion tipo SNE carta
    id_param_ubicacion mediumint,                  -- cambios de ubicacion en predios
    -- parametros giro
    id_param_comuna_exenta mediumint,              -- comunas exentas
    id_param_tasa mediumint not null,              -- estructura de tasas por comuna y destino
    id_param_bam mediumint,                        -- predios con beneficio adulto mayor
    id_param_sin_sobretasa mediumint,              -- predios sin sobretasa
    -- id test base, con los resultados esperados (para procesos de tipo test)
    id_test_base mediumint,                        -- -> av30_proceso.proceso.id
    id_test mediumint,                             -- -> av30_proceso.test.id
    ind_detencion decimal(1,0),
    primary key (id)
);

alter table av30_proceso.proceso add index simulacion(eac, simulacion, tipo);

create table av30_proceso.factor_avaluo_global (
    id_param mediumint not null,
    eac_base varchar(10) not null,
    factor_avaluo_global decimal(9,6) not null,
    primary key (id_param, eac_base)
);

-- 5. av30_muestras:

create table av30_muestras.muestra (
    rol varchar(15) not null,
    tipo_muestra varchar(5),
    valor decimal(20,6) not null,
    primary key (rol)
);

-- 6. av30_param_construccion:

create table av30_param_construccion.clase_construccion (
    cod_clase varchar(5) not null,
    descripcion varchar(100) not null,
    primary key (cod_clase)
);

-- param compuesto, nombre = 'factor_comercial'
create table av30_param_construccion.factor_comercial_predio (
    id_param mediumint not null,
    rol varchar(15) not null,
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),
    foreign key fk_fcpr_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key(id_param, rol)
);

-- param compuesto, nombre = 'factor_comercial'
create table av30_param_construccion.factor_comercial_linea (
    id_param mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),
    foreign key fk_fcli_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key(id_param, rol, num_linea)
);

-- estructura de factores de construccion asociados a grupos de comunas: factor por grupo
-- param compuesto, nombre = 'factor_grupo_comunal'
create table av30_param_construccion.factor_grupo_comunal (
    id_param mediumint not null,
    cod_grupo_comunas varchar(5) not null,
    factor decimal(5,2) not null,
    foreign key fk_fccm_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_grupo_comunas)
);

-- estructura de factores de construccion asociados a grupos de comunas: comunas en grupos
-- param compuesto, nombre = 'factor_grupo_comunal'
create table av30_param_construccion.grupo_comunal (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_grupo_comunas varchar(5) not null,
    foreign key fk_fcgc_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna)
);

-- estructura de factores de depreciacion: factor por clase de construccion
create table av30_param_construccion.factor_depreciacion (
    id_param mediumint not null,
    cod_clase varchar(5) not null,
    depreciacion decimal(8,4) not null,
    max_depreciacion decimal(8,4) not null,
    foreign key fk_fdep_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_clase)
);

-- estructura de factores de pisos (coef de construccion en altura, CCA)
create table av30_param_construccion.factor_construccion_altura (
    id_param mediumint not null,
    cod_clase varchar(5),
    calidad decimal(2,0),
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(6,3) not null,
    foreign key fk_fcca_prmc(id_param) references av30_proceso.param_compuesto(id)
);

alter table av30_param_construccion.factor_construccion_altura add index idx_fcca_pk(id_param, cod_clase, calidad, piso_desde);

create table av30_param_construccion.sin_coef_altura (
    id_param mediumint not null,
    rol varchar(15) not null,
    foreign key fk_sca_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- estructura de valores de construccion asociados a clase y calidad: valores por clase y calidad
create table av30_param_construccion.valor_construccion (
    id_param mediumint not null,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor decimal(20,4) not null,
    foreign key fk_vaco_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_clase, calidad)
);

-- ML (ALGES)

create table av30_param_construccion.clase_construccion_ml (
    cod_clase varchar(5) not null,
    cod_clase_ml varchar(2) not null,
    primary key (cod_clase)
);

create table av30_param_construccion.destino_ml (
    cod_destino varchar(5) not null,
    cod_destino_ml varchar(2) not null,
    primary key (cod_destino)
);

create table av30_param_construccion.zona_ml (
    cod_direccion_regional varchar(5) not null,
    cod_comuna varchar(5) not null,
    cod_zona_ml varchar(2) not null,
    primary key (cod_direccion_regional, cod_comuna)
);

create table av30_param_construccion.coef_construccion_ml (
    id_param mediumint not null,
    clase varchar(5) not null,
    -- coeficientes para calculo de probabilidad de pertenencia a clase
    cls_calidad decimal(20,15) not null,
    cls_calidad_dummy decimal(20,15) not null,
    cls_dest_bodega_habitacional decimal(20,15) not null,
    cls_dest_comercio decimal(20,15) not null,
    cls_dest_equipamiento decimal(20,15) not null,
    cls_dest_estacionamiento decimal(20,15) not null,
    cls_dest_habitacional decimal(20,15) not null,
    cls_dest_oficina decimal(20,15) not null,
    cls_dest_otros decimal(20,15) not null,
    cls_dest_productivo decimal(20,15) not null,
    cls_zona_austral decimal(20,15) not null,
    cls_zona_centro decimal(20,15) not null,
    cls_zona_norte decimal(20,15) not null,
    cls_zona_sur decimal(20,15) not null,
    cls_cons_0_1979 decimal(20,15) not null,
    cls_cons_1980_1999 decimal(20,15) not null,
    cls_cons_2000_2009 decimal(20,15) not null,
    cls_cons_2010_ decimal(20,15) not null,
    cls_num_pisos decimal(20,15) not null,
    cls_unidades_en_bc decimal(20,15) not null,
    -- coeficientes de avaluo
    avl_intercepto decimal(20,15) not null,
    avl_calidad decimal(20,15) not null,
    avl_mtrl_acero decimal(20,15) not null,
    avl_mtrl_adobe decimal(20,15) not null,
    avl_mtrl_albanileria decimal(20,15) not null,
    avl_mtrl_hormigon decimal(20,15) not null,
    avl_mtrl_madera decimal(20,15) not null,
    avl_mtrl_prefabricado decimal(20,15) not null,
    avl_num_pisos decimal(20,15) not null,
    avl_unidades_en_bc decimal(20,15) not null,
    primary key (id_param, clase)
);

-- 7. av30_param_giro:

create table av30_param_giro.bam (
    id_param mediumint not null,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    foreign key fk_bam_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

create table av30_param_giro.comuna_exenta (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    foreign key fk_coex_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna)
);

create table av30_param_giro.sin_sobretasa (
    id_param mediumint not null,
    rol varchar(15) not null,
    foreign key fk_ssts_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- 8. av30_param_predio:

create table av30_param_predio.damnificado (
    id_param mediumint not null,
    rol varchar(15) not null,
    estado varchar(1),
    foreign key fk_damn_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

create table av30_param_predio.dfl2 (
    id_param mediumint not null,
    rol varchar(15) not null,
    fraccion_dfl2 decimal(5,4),
    foreign key fk_dfl2_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

create table av30_param_predio.exencion (
    id_param mediumint not null,
    tipo varchar(1) not null, -- valores: L (linea), P (predio)
    codigo varchar(5) not null,
    nombre varchar(50) null,
    factor decimal(4,2) not null,
    exencion_dfl2 decimal(1,0) not null, 
    foreign key fk_exnc_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, tipo, codigo)
);

create table av30_param_predio.sne (
    id_param mediumint not null,
    rol varchar(15) not null,
    tiene_sobretasa int not null,
    foreign key fk_sne_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

create table av30_param_predio.tipo_sne_carta (
    id_param mediumint not null,
    rol varchar(15) not null,
    tipo_sne_carta decimal(1) not null,
    foreign key fk_tsne_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- 9. av30_param_suelo:

create table av30_param_suelo.tipo_camino (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    nombre2 varchar(100) not null,
    primary key (codigo)
);

create table av30_param_suelo.tipo_camino_map (
    codigo1 varchar(5) not null,
    codigo2 varchar(5) not null,
    primary key (codigo1)
);

create table av30_param_suelo.clase_suelo (
    codigo varchar(5) not null,
    nombre varchar(100) not null,
    primary key (codigo)
);

-- estructura de factores de distancia a camino: factor por grupo de comunas, tipo camino, y tramo
create table av30_param_suelo.factor_distancia_camino (
    id_param mediumint not null,
    cod_grupo_comunas varchar(5),
    tipo_camino varchar(5) not null,
    distancia_desde decimal(6,2) not null,
    distancia_hasta decimal(6,2),
    porcentaje_rebaja decimal(5,2) not null,
    foreign key fk_fdcm_prmc(id_param) references av30_proceso.param_compuesto(id),
    unique key (id_param, cod_grupo_comunas, tipo_camino, distancia_desde)
);

-- estructura de factores de distancia a camino: comuna y grupo asociado
create table av30_param_suelo.factor_distancia_camino_comuna (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_grupo_comunas varchar(5) not null,
    foreign key fk_fdcc_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna)
);

-- valores de suelo asociados a comuna, sector y clase
create table av30_param_suelo.valor_suelo (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor decimal(20,4) not null,
    foreign key fk_vasu_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, sector, clase)
);

-- 10. av30_param_terreno:

-- estructura de datos de terreno predios, detalle
create table av30_param_terreno.datos_terreno_predio (
    id_param mediumint not null,
    rol varchar(15) not null,
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    foreign key fk_dtpr_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- estructura de datos de terreno lineas, detalle
create table av30_param_terreno.datos_terreno_linea (
    id_param mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0),
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    foreign key fk_dtli_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol, num_linea)
);


create table av30_param_terreno.factor_altura (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    foreign key fk_falt_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah, piso_desde)
);

create table av30_param_terreno.factor_frente_fondo (
    id_param mediumint not null,
    cuociente_desde decimal(8,3) not null,
    cuociente_hasta decimal(8,3),
    factor decimal(5,2) not null,
    foreign key fk_ffrf_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cuociente_desde)
);

-- estructura de factor superficie
create table av30_param_terreno.factor_superficie (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_desde decimal(12) not null,
    superficie_hasta decimal(12),
    factor decimal(8,2) not null,
    foreign key fk_fsup_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah, superficie_desde)
);

create table av30_param_terreno.frente (
    id_param mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    frente decimal(8,2) not null,
    foreign key fk_frnt_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, rol)
);

-- estructura de valores de terreno, por comuna y area homogenea
create table av30_param_terreno.valor_terreno (
    id_param mediumint not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_minima decimal(12),
    superficie_maxima decimal(12),
    valor decimal(20,4) not null,
    foreign key fk_vate_prmc(id_param) references av30_proceso.param_compuesto(id),
    primary key (id_param, cod_comuna, cod_ah)
);

alter table av30_param_terreno.valor_terreno add index idx_vte_idp(id_param);

create table av30_param_terreno.ah_cartografia (
    rol varchar(15),
    ah_mantenedor varchar(6),
    ah_cartografia varchar(6)
);

alter table av30_param_terreno.ah_cartografia add index idx_ahca(rol);

-- 11. av30_result:

create table av30_result.predio (
    id_proceso mediumint not null,
    rol_cnp varchar(15) not null,
    cod_comuna_actual varchar(5) not null,
    -- nombre_comuna_actual varchar(100) not null,
    cod_direccion_regional varchar(5) not null,
    -- nombre_direccion_regional varchar(100) not null,
    manzana_actual varchar(5) not null,
    num_predio_actual varchar(5) not null,
    rol_cnp_padre varchar(15),
    direccion varchar(100),
    propietario varchar(100),
    direccion_postal varchar(100),
    cod_comuna_postal varchar(5),
    cod_postal varchar(5),
    rut_propietario varchar(20),    
    eac_base varchar(10) not null,
    tipo varchar(5) not null,
    tipo_sne varchar(5),
    tipo_camino varchar(5),
    -- nombre_camino varchar(100),
    distancia_a_camino decimal(10,2),
    sector varchar(3),
    cod_clase varchar(5),
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    -- nombre_destino varchar(100),
    cod_ubicacion_vigente varchar(5),
    cod_ubicacion_simulacion varchar(5),
    superficie decimal(12,2) not null,
    superficie_terreno decimal(12,2), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion decimal(12,2), -- suma de superficie de lineas de construccion
    superficie_hijos decimal(12,2), -- suma de superficie de hijos (en predios compuestos)
    volumen_construccion decimal(12,2), -- suma de volumen de lineas de construccion
    superficie_agregada decimal(12,2) not null,
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    ah_vigente varchar(6),
    ah_simulacion varchar(6),
    rol_cnp_bc1 varchar(15),
    rol_cnp_bc2 varchar(15),
    es_futuro decimal(1,0) not null,
    es_sne decimal(1,0) not null,
    piso_maximo_catastro decimal(3,0),
    piso_maximo_calculado decimal(3,0),
    rol_superficie_maxima varchar(15),
    num_linea_superficie_maxima int,
    cod_caso_excepcional varchar(5),
    -- nombre_caso_excepcional varchar(500),
    -- factores terreno (de linea de terreno con superficie maxima)
    factor_altura decimal(5,2),
    factor_caso_excepcional decimal(4,2),
    factor_corrector_terreno decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    -- factor suelo (avaluo agricola), a nivel de predio
    factor_distancia_camino decimal(5,2),
    valor_unitario_terreno decimal(20,4),
    tipo_carta varchar(2),
    -- muestra
    avaluo_muestra_uf decimal(20,6),
    avaluo_muestra_pesos decimal(20,0),
    -- avaluo vigente
    avaluo_terreno_vigente decimal(20,0),
    avaluo_construccion_vigente decimal(20,0),
    avaluo_vigente decimal(20,0),
    -- avaluo simulacion
    avaluo_terreno_hijos decimal(20,0) not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion_patronal decimal(20,0) not null,
    avaluo_construccion_no_patronal decimal(20,0) not null,
    avaluo_construccion_hijos decimal(20,0) not null,
    avaluo_construccion_m3 decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    factor_prorrateo_bc1 decimal(9,6),
    avaluo_bc1 decimal(20,0) not null,
    factor_prorrateo_bc2 decimal(9,6),
    avaluo_bc2 decimal(20,0) not null,
    avaluo_bienes_comunes_terreno decimal(20,0) not null,
    avaluo_bienes_comunes_construccion decimal(20,0) not null,
    avaluo_bienes_comunes decimal(20,0) not null,
    avaluo_global decimal(20,0) not null,
    factor_avaluo_global decimal(9,6),
    avaluo decimal(20,0) not null,
    -- avaluo exento vigente
    avaluo_exento_vigente decimal(20,0) not null,
    -- avaluo exento simulacion
    cod_exencion varchar(5),
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6),
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento_lineas decimal(20,0),
    avaluo_exento_comuna decimal(20,0),
    avaluo_exento_destino decimal(20,0),
    avaluo_exento_factor decimal(20,0),
    avaluo_exento_hijos decimal(20,0),
    avaluo_exento_plenos_derechos decimal(20,0),
    avaluo_exento decimal(20,0) not null,
    tipo_avaluo_exento varchar(5),
    -- tasas
    tasa_vig_tramo1 decimal(5,3),
    tasa_vig_tramo2 decimal(5,3),
    tasa_sim_tramo1 decimal(5,3),
    tasa_sim_tramo2 decimal(5,3),
    -- contribucion vigente (cuota semestral)
    cuota_neta_vigente_sin_beneficios decimal(20,0),
    cuota_total_vigente decimal(20,0),
    -- contribucion simulacion (cuota semestral, valores sin beneficios)
    cuota_neta decimal(20,0),
    cuota_adicional decimal(20,0),
    sobretasa decimal(20,0),
    -- contribucion simulacion (cuota semestral, valores con beneficios de adulto mayor y alza gradual)
    cuota_base decimal(20,0),
    bam_aplica decimal(1,0),
    cuota_neta_1 decimal(20,0),
    cuota_adicional_1 decimal(20,0),
    sobretasa_1 decimal(20,0),
    cuota_total_1 decimal(20,0),
    concepto_1 varchar(1),
    cuota_neta_2 decimal(20,0),
    cuota_adicional_2 decimal(20,0),
    sobretasa_2 decimal(20,0),
    cuota_total_2 decimal(20,0),
    concepto_2 varchar(1),
    cuota_neta_3 decimal(20,0),
    cuota_adicional_3 decimal(20,0),
    sobretasa_3 decimal(20,0),
    cuota_total_3 decimal(20,0),
    concepto_3 varchar(1),
    cuota_neta_4 decimal(20,0),
    cuota_adicional_4 decimal(20,0),
    sobretasa_4 decimal(20,0),
    cuota_total_4 decimal(20,0),
    concepto_4 varchar(1),
    cuota_neta_5 decimal(20,0),
    cuota_adicional_5 decimal(20,0),
    sobretasa_5 decimal(20,0),
    cuota_total_5 decimal(20,0),
    concepto_5 varchar(1),
    cuota_neta_6 decimal(20,0),
    cuota_adicional_6 decimal(20,0),
    sobretasa_6 decimal(20,0),
    cuota_total_6 decimal(20,0),
    concepto_6 varchar(1),
    cuota_neta_7 decimal(20,0),
    cuota_adicional_7 decimal(20,0),
    sobretasa_7 decimal(20,0),
    cuota_total_7 decimal(20,0),
    concepto_7 varchar(1),
    cuota_neta_8 decimal(20,0),
    cuota_adicional_8 decimal(20,0),
    sobretasa_8 decimal(20,0),
    cuota_total_8 decimal(20,0),
    concepto_8 varchar(1),
    -- llaves
    primary key (id_proceso, rol_cnp),
    foreign key fk_pred_proc (id_proceso)
        references av30_proceso.proceso (id)
);

alter table av30_result.predio
    add cod_comuna_cnp varchar(5) as (substr(rol_cnp, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol_cnp, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol_cnp, 11, 5)),
    add rol_actual varchar(15) as (concat(cod_comuna_actual, manzana_actual, num_predio_actual)),
    add rut_propietario_num varchar(20) as (left(rut_propietario, length(rut_propietario) - 2)),
    add rut_propietario_dv varchar(1) as (case when trim(rut_propietario) = '-' then ' ' else right(rut_propietario, 1) end);

alter table av30_result.predio add index idx_prd_cmn(id_proceso, cod_comuna_actual);
alter table av30_result.predio add index idx_prd_rolact(id_proceso, rol_actual);
alter table av30_result.predio add index idx_prd_cmncnp(id_proceso, cod_comuna_cnp);

create table av30_result.linea (
    id_proceso mediumint not null,
    rol_cnp varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    cod_destino varchar(5),
    superficie decimal(11,2),
    -- datos linea construccion    
    ano_construccion decimal(4,0),
    cod_clase varchar(5),     -- usado tambien por lineas de suelo
    calidad decimal(2,0),
    numero_piso decimal(3,0), -- parece no estar usandose
    cod_condicion varchar(5),
    -- datos linea suelo
    sector varchar(3),
    -- datos linea terreno
    cod_ah_vigente varchar(6),
    cod_ah varchar(6),
    frente decimal(8,2),
    fondo decimal(9,0),
    cuoc_frente_fondo decimal(8,3),
    cod_caso_excepcional varchar(5),
    -- factores terreno
    factor_altura decimal(5,2),
    factor_caso_excepcional decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    -- factores suelo
    factor_distancia_camino decimal(5,2),
    -- factores construccion
    factor_condicion_especial decimal(5,2),
    factor_construccion_altura decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_grupo_comunal decimal(5,2),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    -- avaluo
    avaluo_vigente decimal(20,0),
    valor_unitario decimal(20,4),
    factor_actualizacion decimal(7,6),
    valor_unitario_actualizado decimal(20,4),
    avaluo decimal(20,0),
    -- avaluo exento
    cod_exencion varchar(5),
    factor_exencion decimal(10,6),
    avaluo_exento decimal(20,0),
    -- llaves
     primary key (id_proceso, rol_cnp, tipo, num_linea),
     foreign key fk_line_proc (id_proceso)
        references av30_proceso.proceso (id),
     foreign key fk_line_pred (id_proceso, rol_cnp)
        references av30_result.predio (id_proceso, rol_cnp)
);

alter table av30_result.linea
    add cod_comuna_cnp varchar(5) as (substr(rol_cnp, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol_cnp, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol_cnp, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    add tipo_suelo decimal(1,0) as (tipo_terreno);

alter table av30_result.linea add index idx_lin_cmncnp(id_proceso, cod_comuna_cnp);

-- 12. av30_simulacion:

create table av30_simulacion.predio (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    cod_comuna varchar(5) not null,  -- comuna actual
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')),
    es_futuro decimal(1,0) not null,
    primary key (id_proceso, rol)
);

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
    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_avaluo_bc (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_terreno decimal(20,0) not null,
    -- avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) not null,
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
    avaluo_lineas_terreno decimal(20,0) not null,
    avaluo_lineas_construccion decimal(20,0) not null,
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
    avaluo_exento decimal(20,0)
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
    primary key (id_proceso, rol)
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
    primary key (id_proceso, rol, tipo, num_linea)
);

create table av30_simulacion.predio_exencion_linea (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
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
    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_exencion_destino (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_destino varchar(5) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol, cod_destino)
);

create table av30_simulacion.predio_exencion_partes (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table av30_simulacion.predio_exencion_plena (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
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
    primary key (id_proceso, rol)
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

create table av30_simulacion.linea (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    -- se toma desde tabla frente (frente.csv)
    frente decimal(8,2),
    -- se toma desde datos_linea_terreno (BRSIMDOSLINEAS.txt, BRSIMPLAPRED.txt)
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(5,2),
    -- se toma desde factor_altura (BRSIMALTURA.txt)
    factor_altura decimal(5,2),
    -- se toma desde factor_comercial (BRSIMCFCCOM.txt)
    factor_guia_comercial decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    -- se toma desde comuna_grupo_comunal, grupo_comunal (...)
    factor_comuna decimal(5,2),
    -- se toma desde condicion_construccion (...)
    factor_condicion decimal(5,2),
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno)
    ;

-- factores lineas terreno:
--    ALTRA(5,2): altura
--    CORTE(5,2): corrector terreno
--    FREFO(5,2): frente fondo
--    SUPER(5,2): superficie

-- factores lineas construccion:
--    CMUNA(5,2): comuna
--    CONDI(5,2): condicion
--    CORCM(6,2): corrector comercial
--    DEPRE(6,3): depreciacion
--    GUICM(6,2): guia comercial
--    OTROS(6,2): otros

create table av30_simulacion.linea_factor (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    cod_factor varchar(5) not null,
    factor_calc decimal(6,3),
    factor_ext decimal(6,3),
    factor decimal(6,3) as (coalesce(factor_ext, factor_calc)),
    primary key (id_proceso, rol, tipo, num_linea, cod_factor)
);

create table av30_simulacion.linea_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    -- factores terreno
    factor_altura decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    factor_rebaja_camino decimal(5,2),
    valor_unitario decimal(20,4) not null,
    primary key (id_proceso, rol, num_linea)
);

create table av30_simulacion.linea_construccion (
    id_proceso mediumint not null,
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
    primary key (id_proceso, rol, num_linea)
);

-- version de avaluo de construccion basado en machine learning
create table av30_simulacion.linea_construccion_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4) not null,
    -- variables para calculo de probabilidad de pertenencia a clase
    calidad decimal(2) not null,
    calidad_dummy decimal(1) not null,
    dest_bodega_habitacional decimal(1) not null,
    dest_comercio decimal(1) not null,
    dest_equipamiento decimal(1) not null,
    dest_estacionamiento decimal(1) not null,
    dest_habitacional decimal(1) not null,
    dest_oficina decimal(1) not null,
    dest_otros decimal(1) not null,
    dest_productivo decimal(1) not null,
    zona_austral decimal(1) not null,
    zona_centro decimal(1) not null,
    zona_norte decimal(1) not null,
    zona_sur decimal(1) not null,
    cons_0_1979 decimal(1) not null,
    cons_1980_1999 decimal(1) not null,
    cons_2000_2009 decimal(1) not null,
    cons_2010_ decimal(1) not null,
    num_pisos decimal(4) not null,
    unidades_en_bc decimal(4) not null,
    -- variables para calculo de avaluo
    mtrl_acero decimal(1) not null,
    mtrl_adobe decimal(1) not null,
    mtrl_albanileria decimal(1) not null,
    mtrl_hormigon decimal(1) not null,
    mtrl_madera decimal(1) not null,
    mtrl_prefabricado decimal(1) not null,
    primary key (id_proceso, rol, num_linea)
);

-- version de avaluo de construccion basado en machine learning
create table av30_simulacion.linea_construccion_calc_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4) not null,
    clase varchar(5) not null,
    result_cls decimal(20,6) not null,
    result_avl decimal(20,6) not null,
    primary key (id_proceso, rol, num_linea, clase)
);

-- version de avaluo de construccion basado en machine learning
create table av30_simulacion.linea_construccion_valor_unitario_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4) not null,
    prb_clase1 decimal(20,19) not null,
    prb_clase2 decimal(20,19) not null,
    avl_clase1 decimal(20,6) not null,
    avl_clase2 decimal(20,6) not null,
    valor_unitario decimal(20,6) not null,
    primary key (id_proceso, rol, num_linea)
);

create table av30_simulacion.linea_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    -- avaluo
    valor_unitario decimal(10,0) not null,
    factor_actualizacion decimal(7,6),
    avaluo decimal(20,0) not null,
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea_avaluo
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno);

create table av30_simulacion.linea_avaluo_ml (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,
    -- avaluo
    valor_unitario decimal(10,0) not null,
    factor_actualizacion decimal(7,6),
    avaluo decimal(20,0) not null,
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table av30_simulacion.linea_avaluo_ml
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end),
    add tipo_suelo decimal(1,0) as (tipo_terreno);

create table av30_simulacion.tasas (
    id_proceso mediumint not null,
    eac varchar(5) not null,             -- EAC de la simulacion para caso general, EAC(s) base para sim 0
    cod_destino varchar(5) not null,
    avaluo_desde decimal(20,0) not null, -- moneda EAC (que puede diferir de moneda simulacion)
    avaluo_hasta decimal(20,0),          -- moneda EAC (que puede diferir de moneda simulacion)
    tasa decimal(5,3) not null,
    foreign key fk_tasa_proc(id_proceso) references av30_proceso.proceso(id),
    primary key (id_proceso, eac, cod_destino, avaluo_desde)
);

create table av30_simulacion.cuota_base (
    -- valores ajustados a la moneda de giro
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    es_futuro decimal(1,0) not null,
    avaluo_anterior decimal(20,0),
    avaluo_exento_anterior decimal(20,0),
    cuota_comparacion decimal(20,0),
    cuota_base_calc decimal(20,0) not null,    
    cuota_base decimal(20,0) as (case when es_futuro = 0 then cuota_base_calc else 0 end),
    primary key (id_proceso, rol)
);

create table av30_simulacion.cuota_sag (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    cuota_trimestral decimal(20,0) not null,
    cuota_semestral decimal(20,0) as (
        cuota_trimestral * 2
    ),
    primary key (id_proceso, rol)
);

create table av30_simulacion.cuota_semestral (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    es_futuro decimal(1,0) not null,
    ano_eac decimal(4,0) not null,
    cuota decimal(3,0) not null,
    sin_alza_gradual decimal(20,0) not null,
    neta_calc decimal(20,0) not null,
    adicional_calc decimal(20,0) not null,
    sobretasa_calc decimal(20,0) not null,
    neta_bam decimal(20,0),
    adicional_bam decimal(20,0),
    sobretasa_bam decimal(20,0),
    concepto_ext varchar(1),
    ano decimal(4,0) as (
        ano_eac + truncate((cuota - 1) / 2, 0)),
    semestre decimal(1,0) as (
        mod(cuota - 1, 2) + 1),
    bam_aplica decimal(1,0) as (
        case
            when cuota > 1
                then 0
            when neta_bam is null and adicional_bam is null and sobretasa_bam is null 
                then 0
            when neta_calc + adicional_calc + sobretasa_calc <=
                 coalesce(neta_bam, 0) + coalesce(adicional_bam, 0) + coalesce(sobretasa_bam, 0) 
                then 0
                else 1 
        end),
    neta decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(neta_bam, 0) else neta_calc end),
    adicional decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(adicional_bam, 0) else adicional_calc end),
    sobretasa decimal(20,0) as (
        case when bam_aplica = 1 then coalesce(sobretasa_bam, 0) else sobretasa_calc end),
    total_sin_beneficios decimal(20,0) as (
        sin_alza_gradual + adicional_calc + sobretasa_calc),
    total decimal(20,0) as (
        neta + adicional + sobretasa),
    concepto_calc varchar(1) as (
        case when bam_aplica = 1          then '4' -- adulto mayor
             when total = 0               then '0' -- cuota = 0
             when es_futuro = 1           then '1' -- sin beneficio
             when neta < sin_alza_gradual then '2' -- alza gradual
             else                              '1' -- sin beneficio
        end),
    concepto varchar(1) as (
        coalesce(concepto_ext, concepto_calc)),
    alza_gradual_aplica decimal(1,0) as (
        case when concepto = '2' then 1 else 0 end),
    primary key (id_proceso, rol, cuota)
);

alter table av30_simulacion.cuota_semestral add index idx_cuo_tot(id_proceso, total);

create table av30_simulacion.carta(
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo_carta varchar(2) not null,
    primary key (id_proceso, rol)
);

-- 13. av30_simulacion_ext:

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
    factor_altura decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(4,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_rebaja_camino decimal(5,2),
    factor_superficie decimal(5,2),
    factor_construccion_altura decimal(6,2),
    valor_unitario decimal(10,0),
    primary key (id_proceso, rol)
);

-- predios principales: se omiten BCs, hijos, y futuros
create table av30_simulacion_ext.sim_resumen_predios_ppales (
       id_proceso int not null,
       simulacion decimal(5,1) not null,
       descripcion varchar(100) not null,
       moneda_eac decimal(5,0) not null,
       moneda_simulacion decimal(5,0) not null,
       factor_terreno decimal(5,2) not null,
       factor_construccion decimal(5,2) not null,
       monto_exencion decimal(20,0),
       monto_cambio_tasa decimal(20,0),
       tasa1 decimal(5,3) not null,
       tasa2 decimal(5,3),
       num_predios int not null,
       avaluo_terreno_vig decimal(20,0) not null,
       avaluo_construccion_vig decimal(20,0) not null,
       avaluo_total_vig decimal(20,0) not null,
       avaluo_exento_vig decimal(20,0) not null,
       cuota_neta_calc_vig decimal(20,0) not null,
       cuota_neta_con_benef_vig decimal(20,0) not null,
       cuota_total_con_benef_vig decimal(20,0) not null,
       num_predios_afectos_vig int not null,
       avaluo_terreno_sim decimal(20,0) not null,
       avaluo_construccion_sim decimal(20,0) not null,
       avaluo_bc_terreno_sim decimal(20,0) not null,
       avaluo_bc_construccion_sim decimal(20,0) not null,
       avaluo_bc_sim decimal(20,0) not null,
       avaluo_global_sim decimal(20,0) not null,
       avaluo_total_sim decimal(20,0) not null,
       avaluo_exento_sim decimal(20,0) not null,
       cuota_neta_calc_sim decimal(20,0) not null,
       cuota_neta_con_benef_sim decimal(20,0) not null,
       cuota_total_con_benef_sim decimal(20,0) not null,
       num_predios_afectos_sim int not null,
       num_predios_alza_gradual_sim int not null,
       num_predios_afectos_vig_sim int not null,
       num_predios_exentos_vig_sim int not null,
       primary key (id_proceso)
);

-- 14. av30_stage:

create table av30_stage.bien_comun (
    eac varchar(10),
    cmn_cnp varchar(5),
    comuna varchar(5) as (lpad(cmn_cnp, 5, '0')),
    mnz_cnp varchar(5),
    manzana varchar(5) as (lpad(mnz_cnp, 5, '0')),
    prd_cnp varchar(5),
    predio varchar(5) as (lpad(prd_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    cmn_bc_cnp varchar(5),
    comuna_bc varchar(5) as (lpad(cmn_bc_cnp, 5, '0')),
    mnz_bc_cnp varchar(5),
    manzana_bc varchar(5) as (lpad(mnz_bc_cnp, 5, '0')),
    prd_bc_cnp varchar(5),
    predio_bc varchar(5) as (lpad(prd_bc_cnp, 5, '0')),
    rol_bc varchar(15) as (concat(comuna_bc, manzana_bc, predio_bc)),
    factor_prorrateo decimal(8,6),
    pos varchar(1),
    fecha_carga_dw datetime,
    periodo mediumint
);

alter table av30_stage.bien_comun add index idx_stgbcm_rol(rol, eac);
alter table av30_stage.bien_comun add index idx_stgbcm_rbc(rol, rol_bc);

create table av30_stage.giro (
    comuna_actual varchar(5),
    manzana_actual varchar(5),
    predio_actual varchar(5),
    neta_sem decimal(20,0),
    adicional_sem decimal(20,0),
    sobretasa_sem decimal(20,0),
    sobret_0275_sem decimal(20,0),
    aseo_sem decimal(20,0),
    comuna varchar(5) as (lpad(comuna_actual, 5, '0')),
    manzana varchar(5) as (lpad(manzana_actual, 5, '0')),
    predio varchar(5) as (lpad(predio_actual, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio))
);

alter table av30_stage.giro add index idx_stggir_cmn(comuna);
alter table av30_stage.giro add index idx_stggir_rol(rol);

create table av30_stage.linea (
    peac_eacs_codigo varchar(5),            -- EAC
    pnb_comuna_cnp varchar(5),
    pnb_manzana_cnp varchar(5),
    pnb_predio_cnp varchar(5),
    lp_tipo_linea varchar(1),
    lp_numero decimal(4,0),
    lp_avaluo_total decimal(20,0),
    lp_agno_construccion decimal(4,0),
    lp_superficie_volumen decimal(10,2),    -- superficie o volumen de la linea
    lp_numero_pisos decimal(4,0),           -- numero de pisos de linea de construccion
    lp_coef_guia_com decimal(6,2),
    lp_coef_corrector_com decimal(6,2),
    lp_otro_coef decimal(6,2),              -- otro coeficiente
    lp_superficie decimal(15,2),            -- superficie de linea de tierra segun tipo (Ha o m2)
    lp_coef_guia decimal(6,2),              -- coeficiente guia terreno no agricola
    lp_frente decimal(8,2),
    lp_fondo decimal(9,0),
    lp_coef_uso_exclusivo decimal(5,2),
    lp_coef_corrector_terr decimal(5,2),
    lp_coes_codigo varchar(5),              -- codigo condicion especial
    lp_tiex_codigo varchar(5),              -- identificador exencion
    lp_zdcs_codigo varchar(6),              -- area homogenea para EAC 7, zona caracteristicas similares para EAC 04
    lp_dest_codigo varchar(5),              -- destino
    lp_caco decimal(3,0),                   -- calidad de construccion
    lp_clco_codigo varchar(5),              -- clase de construccion
    lp_esco_codigo varchar(5),              -- estado conservacion
    lp_seco_codigo varchar(3),              -- sector comuna
    lp_clss_codigo varchar(5),              -- subclase de suelo
    lp_coef_edad_construccion decimal(6,3),
    lp_aj_superf decimal(5,2),              -- ajuste superficie (terreno)
    lp_aj_frefondo decimal(5,2),            -- ajuste frente fondo (terreno)
    lp_aj_altura decimal(5,2),
    lp_aj_cexcep_fac decimal(5,2),          -- ajuste caso excepcional (terreno)
    lp_aj_cexcep_cod varchar(5),            -- codigo ajuste caso excepcional (terreno)
    lp_fecha_carga_dw varchar(30),
    peri_agno_mes decimal(6,0),
    fecha_registro datetime,
    comuna varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')),
    predio varchar(5) as (lpad(pnb_predio_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp, lp_tipo_linea, lp_numero)
);

alter table av30_stage.linea add index idx_stglin_cmn(comuna);
alter table av30_stage.linea add index idx_stglin_rol(rol);

create table av30_stage.predio (
    peac_eacs_codigo varchar(5),
    pnb_comuna_cnp varchar(5),
    pnb_manzana_cnp varchar(5),
    pnb_predio_cnp varchar(5),
    peac_grco_codigo varchar(5),
    peac_ubicacion varchar(5),
    peac_dest_codigo varchar(5),
    peac_ind_exencion_total varchar(1),
    peac_ind_fallo varchar(1),
    peac_ind_siniestro varchar(1),
    peac_ind_otro_1 varchar(5),
    peac_ind_otro_2 varchar(5),
    peac_ind_otro_3 varchar(5),
    peac_avaluo_lin_constr decimal(20,0),
    peac_avaluo_lin_tierra decimal(20,0),
    peac_avaluo_total decimal(20,0),
    peac_avaluo_agroindustrial decimal(20,0),
    peac_avaluo_casa_patronal decimal(20,0),
    peac_avaluo_exento decimal(20,0),
    peac_avaluo_oocc decimal(20,0),
    peac_avaluo_global decimal(20,0),
    peac_avaluo_redondeo decimal(20,0),
    peac_tiex_codigo1 varchar(5),
    peac_agno_term_exencion1 decimal(4,0),
    peac_tiex_codigo2 varchar(5),
    peac_agno_term_exencion2 decimal(4,0),
    peac_peri_agno_vig_desde decimal(4,0),
    peac_peri_semestre_vig_desde decimal(1,0),
    peac_peri_agno_vig_hasta decimal(4,0),
    peac_peri_semestre_vig_hasta decimal(1,0),
    peac_dile_codigo_dispo1 varchar(5),
    peac_dile_codigo_dispo2 varchar(5),
    peac_dile_codigo_dispo3 varchar(5),
    peac_dile_codigo_dispo4 varchar(5),
    peac_dile_codigo_dispo5 varchar(5),
    peac_dile_codigo_dispo6 varchar(5),
    peac_superficie_lin_tierra decimal(15,2),
    peac_dole_regional varchar(5),
    peac_dole_numero varchar(10),
    peac_dole_agno decimal(4,0),
    peac_dole_fecha_emision varchar(10),
    peac_contr_ultima_resol varchar(20),
    peac_mov_tipo_movimiento varchar(10),
    peac_mov_unidad varchar(10),
    peac_mov_agno decimal(4,0),
    peac_mov_folio varchar(10),
    peac_mov_fecha_fiscalizacion varchar(10),
    peac_mov_fecha_formulario varchar(10),
    cont_rut_fiscalizador varchar(10),
    cont_dv_fiscalizador varchar(1),
    peac_mov_rut_fiscalizador varchar(10),
    peac_mov_dv_fiscalizador varchar(1),
    peac_mov_clave_peticion varchar(10),
    peac_mov_folio_peticion varchar(10),
    peac_mov_fecha_peticion varchar(10),
    peac_mov_codigo_peticion varchar(10),
    peac_mto_exencion_casa_patronal varchar(10),
    peac_agno_termino_oomm decimal(4,0),
    peac_distancia_a_camino decimal(10,0),
    peac_porc_ajuste decimal(5,2),
    peac_mosaico varchar(10),
    peac_tica_codigo varchar(5),
    peac_ind_otro_4 varchar(5),
    peac_tian_codigo varchar(5),
    pren_comuna_cnp_padre varchar(5),
    pren_manzana_cnp_padre varchar(5),
    pren_predio_cnp_padre varchar(5),
    peac_ind_renovacion_urbana varchar(5),
    peac_ind_padre_hijo varchar(5),
    peac_ind_copropiedad varchar(5),
    peac_rnur_numero decimal(10,0),
    peac_ultima_linea_tierra decimal(4,0),
    peac_ultima_linea_cons varchar(10),
    peac_tipo_exencion varchar(5),
    peac_agno_calculo_exencion decimal(4,0),
    peac_sem_calculo_exencion varchar(1),
    peac_tiop_codigo varchar(5),
    peac_tiex_porc_exen1 decimal(5,2),
    peac_tiex_porc_exen2 decimal(5,2),
    peac_ortofoto varchar(10),
    peac_huso varchar(10),
    peac_utm_este decimal(10,0),
    peac_utm_norte decimal(10,0),
    peac_bc_tipo_coprop varchar(5),
    peac_causal_anu_stasa varchar(5),
    peac_cas_anu_ano decimal(4,0),
    peac_cas_anu_sem decimal(1,0),
    peac_causal_apli_stasa varchar(5),
    peac_cas_ini_ano decimal(4,0),
    peac_cas_ini_sem decimal(1,0),
    peac_cas_ter_ano decimal(4,0),
    peac_cas_ter_sem decimal(1,0),
    peac_cas_decrmu_num varchar(10),
    peac_cas_decrmu_ano decimal(4,0),
    peac_piso_maximo decimal(4,0),
    peac_marca_munic_1 varchar(10),
    peac_marca_munic_2 varchar(10),
    peac_marca_munic_3 varchar(10),
    peac_marca_munic_4 varchar(10),
    peac_subdestino varchar(10),
    peri_agno_mes decimal(6,0),
    peac_fecha_carga_dw varchar(30),
    fecha_registro datetime,
    comuna varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')),
    predio varchar(5) as (lpad(pnb_predio_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    comuna_padre varchar(5) as (
        case when trim(pren_comuna_cnp_padre) = '' then null else lpad(pren_comuna_cnp_padre, 5, '0') end),
    manzana_padre varchar(5) as (
        case when trim(pren_manzana_cnp_padre) = '' then null else lpad(pren_manzana_cnp_padre, 5, '0') end),
    predio_padre varchar(5) as (
        case when trim(pren_predio_cnp_padre) = '' then null else lpad(pren_predio_cnp_padre, 5, '0') end),
    rol_padre varchar(15) as (concat(comuna_padre, manzana_padre, predio_padre)),
    primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)
);

alter table av30_stage.predio add index idx_stgpre_cmn(comuna);
alter table av30_stage.predio add index idx_stgpre_rol(rol);

create table av30_stage.predio_ext (
    pnb_comuna_cnp varchar(5),
    pnb_manzana_cnp varchar(5),
    pnb_predio_cnp varchar(5),
    pnb_ind_existencia varchar(1),
    pnb_agno_vigencia decimal(4,0),
    pnb_sem_vigencia decimal(1,0),
    pnb_fojas_cbr varchar(10),
    pnb_numero_cbr decimal(10,0),
    pnb_agno_cbr decimal(4,0),
    pnb_fecha_cbr varchar(10),
    pnb_comu_codigo_postal varchar(10),
    pnb_cod_postal_postal varchar(10),
    pnb_cod_postal_predial varchar(10),
    pnb_direccion_postal varchar(100),
    pnb_direccion_predial varchar(100),
    pnb_pob_villa_predial varchar(100),
    pnb_cont_rut varchar(10),
    pnb_cont_dv varchar(1),
    pnb_prop_rut varchar(10),
    pnb_prop_dv_rut varchar(1),
    pnb_prop_nombre varchar(100),
    pnb_comuna_cnp_matriz varchar(5),
    pnb_manzana_cnp_matriz varchar(5),
    pnb_predio_cnp_matriz varchar(5),
    pnb_comuna_actual varchar(5),
    pnb_manzana_actual varchar(5),
    pnb_predio_actual varchar(5),
    pnb_ultimo_eac_aplicado varchar(5),
    pnb_pago_contribucion varchar(5),
    pnb_perm_edif_num varchar(10),
    pnb_perm_edif_fecha varchar(10),
    pnb_recep_num varchar(10),
    pnb_recep_fecha varchar(10),
    pnb_decre_term_num varchar(10),
    pnb_decre_term_fecha varchar(10),
    peri_agno_mes decimal(6,0),
    pnb_fecha_carga_dw varchar(30),
    comuna varchar(5) as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana varchar(5) as (lpad(pnb_manzana_cnp, 5, '0')),
    predio varchar(5) as (lpad(pnb_predio_cnp, 5, '0')),
    rol varchar(15) as (concat(comuna, manzana, predio)),
    primary key(pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)
);

alter table av30_stage.predio_ext add index idx_stgprx_rol(rol);

create table av30_stage.predio_descartado (
    rol varchar(15) not null
);

alter table av30_stage.predio_descartado add index idx_prde(rol);

create table av30_stage.datos_terreno_predio (
    rol varchar(15) not null,
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),
    primary key (rol)
);

create table av30_stage.valor_suelo (
    vers varchar(2) not null, 
    cod_comuna varchar(5) not null,
    sector varchar(3) not null,
    clase varchar(5) not null,
    valor1 decimal(15,4) not null,
    valor2 decimal(15,4),
    valor3 decimal(15,4),
    primary key (vers, cod_comuna, sector, clase)
);

create table av30_stage.coef_clasificacion_construccion_ml (
    variable varchar(100) not null,
    valor_modelo1 decimal(20,15) not null,
    valor_modelo2 decimal(20,15) not null,
    primary key (variable)
);

create table av30_stage.coef_valorizacion_construccion_ml (
    variable varchar(100) not null,
    valor_modelo1 decimal(20,15) not null,
    valor_modelo2 decimal(20,15) not null,
    primary key (variable)
);

-- 15. avaluo30:

create table avaluo30.tarea (
    id int not null auto_increment,
    id_proceso mediumint not null,
    cod_comuna varchar(5) not null,
    tarea varchar(500) not null,
    inicio datetime(3) not null,
    fin datetime(3),
    duracion int as (round(timestampdiff(microsecond, inicio, fin) / 1000)),
    primary key (id),
    unique (id_proceso, cod_comuna, tarea)
);

-- 16. foreign keys

/*
alter table av30_catastro.catastro
    add foreign key fk_cata_eac (eac)
        references av30_proceso.eac (eac);
*/

alter table av30_catastro.predio
    add foreign key fk_pred_cata (id_catastro)
        references av30_catastro.catastro (id);

/*
alter table av30_catastro.predio
    add foreign key fk_pred_eac (eac_base)
        references av30_proceso.eac (eac);
*/

alter table av30_catastro.bien_comun
    add foreign key fk_bbcc_pred (id_catastro, rol_predio)
        references av30_catastro.predio (id_catastro, rol)
        on delete cascade;

alter table av30_catastro.bien_comun
    add foreign key fk_bbcc_bien (id_catastro, rol_bien_comun)
        references av30_catastro.predio (id_catastro, rol);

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
        references av30_catastro.catastro (id);

alter table av30_catastro.catastro_cuota_sag
    add foreign key fk_ccus_cata (id_catastro)
        references av30_catastro.catastro (id);

alter table av30_catastro.cuota
    add foreign key fk_cuot_ccuo (id_catastro_cuota)
        references av30_catastro.catastro_cuota (id);

alter table av30_catastro.cuota_sag
    add foreign key fk_cuos_ccus (id_catastro_cuota_sag)
        references av30_catastro.catastro_cuota_sag (id);
    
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

alter table av30_general.comuna
    add foreign key fk_cmna_dreg (cod_direccion_regional)
        references av30_general.direccion_regional (codigo);

alter table av30_proceso.eac
    add foreign key fk_eac_srie (serie)
        references av30_proceso.serie (codigo)
        on delete cascade;

alter table av30_proceso.eac
    add foreign key fk_eacb_eac (eac_base)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.eac
    add foreign key fk_eacn_eac (eac_negocio)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.tasas_eac
    add foreign key fk_teac_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.valor_construccion_eac
    add foreign key fk_vcea_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.valor_terreno_eac
    add foreign key fk_vtea_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.param_proceso
    add foreign key fk_ppea_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.param_compuesto
    add foreign key fk_pcmp_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;

alter table av30_proceso.param_compuesto
    add foreign key fk_pcmp_pcmp (id_ref)
        references av30_proceso.param_compuesto(id);

alter table av30_proceso.proceso
    add foreign key fk_proc_eac (eac)
        references av30_proceso.eac (eac);

alter table av30_proceso.proceso
    add foreign key fk_proc_cata (id_catastro)
        references av30_catastro.catastro (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_proc (id_avaluo)
        references av30_proceso.proceso (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pprc (id_param_proceso)
        references av30_proceso.param_proceso (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfag (id_param_factor_avaluo_global)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfdc (id_param_factor_distancia_camino)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pvsu (id_param_valor_suelo)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pdtp (id_param_datos_terreno_predio)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pdtl (id_param_datos_terreno_linea)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfal (id_param_factor_altura)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfff (id_param_factor_frente_fondo)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfsu (id_param_factor_superficie)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pfre (id_param_frente)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.proceso
    add foreign key fk_proc_pvte (id_param_valor_terreno)
        references av30_proceso.param_compuesto (id);

alter table av30_proceso.factor_avaluo_global
    add foreign key fk_favg_eac (eac_base)
        references av30_proceso.eac (eac);

alter table av30_proceso.factor_avaluo_global
    add foreign key fk_favg_prmc (id_param)
        references av30_proceso.param_compuesto(id);

alter table av30_simulacion.tasas
    add foreign key fk_tasa_eac (eac)
        references av30_proceso.eac (eac)
        on delete cascade;
