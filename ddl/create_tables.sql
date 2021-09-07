/* drop tables */

drop table if exists sim_contribucion cascade;
drop table if exists sim_linea cascade;
drop table if exists sim_participacion_bien_comun cascade;
drop table if exists sim_predio_compuesto cascade;
drop table if exists sim_predio cascade;

drop table if exists beneficio_adulto_mayor cascade;
drop table if exists comuna_area_homogenea cascade;
drop table if exists calidad_linea cascade;
drop table if exists comuna_grupo_comunal cascade;
drop table if exists condicion_linea_construccion cascade;
drop table if exists exencion_predio cascade;
drop table if exists factor_altura cascade;
drop table if exists factor_avaluo_global cascade;
drop table if exists factor_comercial cascade;
drop table if exists factor_frente_fondo cascade;
drop table if exists factor_predio_ah cascade;
drop table if exists factor_superficie cascade;
drop table if exists mapeo_clase_calidad cascade;
drop table if exists piso_comuna cascade;
drop table if exists sobretasa_predio cascade;
drop table if exists tasa_comuna cascade;

drop table if exists area_homogenea cascade;
drop table if exists calidad cascade;
drop table if exists clase cascade;
drop table if exists grupo_comunal cascade;
drop table if exists simulacion cascade;

drop table if exists linea cascade;
drop table if exists participacion_bien_comun cascade;
drop table if exists predio_compuesto cascade;
drop table if exists predio_eac cascade;
drop table if exists propiedad cascade;
drop table if exists predio cascade;
drop table if exists eac_base cascade;
drop table if exists eac cascade;

drop table if exists comuna cascade;
drop table if exists destino cascade;
drop table if exists exencion cascade;

/* create tables */

create table area_homogenea
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_ah varchar(5) not null,
    nombre_ah varchar(100) not null,
    factor decimal(8,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, simulacion, cod_ah),
    unique (eac, _simulacion, cod_ah)
);

create table beneficio_adulto_mayor
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_comuna varchar(5) not null,
    manzana varchar(5) not null,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, cod_comuna, manzana, rol)
);

create table calidad
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor_uf decimal(8,2) not null,
    descripcion varchar(100) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, simulacion, cod_clase, calidad),
    unique (eac, _simulacion, cod_clase, calidad)
);

create table calidad_linea
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_comuna varchar(5),
    manzana decimal(5,0),
    rol varchar(15),
    num_linea decimal(4,0),
    calidad decimal(2,0) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),
    _cod_comuna varchar(5) generated always as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) generated always as (coalesce(manzana, '_')),
    _rol varchar(15) generated always as (coalesce(rol, '_')),
    _num_linea decimal(4,0) generated always as (coalesce(num_linea, -1)),
    
    unique (eac, _simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

create table clase
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_clase varchar(5) not null,
    tipo varchar(1) not null check (tipo in ('C','S')) comment 'C (construccion), S (suelo)',
    depreciacion decimal(8,4) not null,
    max_depreciacion decimal(8,4) not null,
    descripcion varchar(100) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, simulacion, cod_clase),
    unique (eac, _simulacion, cod_clase)
);

create table comuna
(
    cod_comuna varchar(5) not null,
    nombre_comuna varchar(100) not null,
    primary key (cod_comuna)
);

create table comuna_area_homogenea
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_ah varchar(5) not null,
    cod_comuna varchar(5) not null,
    superficie_maxima decimal(8,2) not null,
    valor_uf decimal(8,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, cod_ah, cod_comuna)
);

create table comuna_grupo_comunal
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_grupo_comunal varchar(5) not null,
    cod_comuna varchar(5) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, cod_grupo_comunal, cod_comuna)
);

create table condicion_linea_construccion
(
    -- eac varchar(10) not null,
    -- simulacion decimal(4,0) not null,
    cod_condicion varchar(5) not null,
    descripcion varchar(50),
    factor decimal(4,2) not null,
    primary key (/* eac, simulacion, */ cod_condicion)
);

create table destino
(
    cod_destino varchar(5) not null,
    descripcion varchar(100) not null,
    primary key (cod_destino)
);

create table eac
(
    eac varchar(10) not null,
    serie varchar(1) not null check (serie in ('A','N')) comment 'A (agricola), N (no agricola)',
    ano decimal(4,0) not null,
    descripcion varchar(100),
    primary key (eac)
);

create table eac_base
(
    eac varchar(10) not null,
    eac_base varchar(10) not null,
    tasa_menor decimal(5,3) not null,
    tasa_mayor decimal(5,3) not null,
    ipc decimal(8,2) not null,
    primary key (eac, eac_base)
);

create table exencion
(
    cod_exencion varchar(5) not null,
    descripcion varchar(50) null,
    factor decimal(4,2) not null,
    primary key (cod_exencion)
);

create table exencion_predio
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    rol varchar(15) not null,
    cod_exencion varchar(5) not null,
    factor_exencion decimal(4,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, rol, cod_exencion)
);

create table factor_altura
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_ah varchar(5) not null,
    cod_comuna varchar(5) not null,
    cod_ubicacion varchar(5) not null, -- falta constraint con valores (o tabla codigos)
    factor decimal(5,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, cod_ah, cod_comuna, cod_ubicacion)
);

create table factor_avaluo_global
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    eac_origen varchar(10) not null,
    factor decimal(5,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, eac_origen)
);

create table factor_comercial
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_comuna varchar(5),
    manzana decimal(5,0),
    rol varchar(15),
    num_linea decimal(4,0),
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),
    _cod_comuna varchar(5) generated always as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) generated always as (coalesce(manzana, '_')),
    _rol varchar(15) generated always as (coalesce(rol, '_')),
    _num_linea decimal(4,0) generated always as (coalesce(num_linea, -1)),
    
    unique (eac, _simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

create table factor_frente_fondo
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    inicio_cuo decimal(8,3) not null,
    fin_cuo decimal(8,3),
    factor decimal(5,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, inicio_cuo)
);

create table factor_predio_ah
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_comuna varchar(5) not null,
    manzana decimal(5,0) not null,
    rol varchar(15) not null,
    cod_ah varchar(5) not null,
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),
    _cod_comuna varchar(5) generated always as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) generated always as (coalesce(manzana, '_')),
    _rol varchar(15) generated always as (coalesce(rol, '_')),
    _cod_ah decimal(4,0) generated always as (coalesce(cod_ah, -1)),
    
    unique (eac, _simulacion, _cod_comuna, _manzana, _rol, _cod_ah)
);

create table factor_superficie
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_ah varchar(5) not null,
    cod_comuna varchar(5) not null,
    superficie decimal(8,3) not null,
    factor decimal(5,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, cod_ah, cod_comuna, superficie)
);

create table grupo_comunal
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_grupo_comunal varchar(5) not null,
    factor decimal(5,2) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, simulacion, cod_grupo_comunal),
    unique (eac, _simulacion, cod_grupo_comunal)
);

create table linea
(
    eac varchar(10) not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    ano_construccion decimal(4,0),
    superficie decimal(10,0),
    frente decimal(8,2) comment 'frente en metros',
    numero_piso decimal(3,0),
    cod_excepcion varchar(5) comment 'cod excepcion terreno',
    factor_excepcion decimal(5,2) comment 'factor excepcion terreno',
    cod_clase varchar(5),
    calidad decimal(2,0),
    primary key (eac, rol, num_linea)
);

create table mapeo_clase_calidad
(
    eac_origen varchar(10) not null,
    cod_clase_origen varchar(5) not null,
    calidad_origen decimal(2,0) not null,
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac_origen, cod_clase_origen, calidad_origen, eac, _simulacion)
);

create table participacion_bien_comun
(
    eac varchar(10) not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(5,3) not null,
    primary key (eac, rol_predio, rol_bien_comun)
);

create table piso_comuna
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_comuna varchar(5) not null,
    piso decimal(3,0) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, cod_comuna)
);

create table predio
(
    rol varchar(15) not null,
    cod_comuna varchar(5) not null,
    manzana varchar(5) not null,
    num_predio varchar(5) not null,
    direccion varchar(100),
    primary key (rol)
);

create table predio_compuesto
(
    eac varchar(10) not null,
    rol_predio varchar(15) not null,
    rol_parte varchar(15) not null,
    primary key (eac, rol_predio, rol_parte)
);

create table predio_eac
(
    eac varchar(10) not null,
    rol varchar(15) not null,
    tipo varchar(5) check (tipo is null or tipo in ('BC','CO','PA','PL','RP')) comment 'BC (bien comun), CO (copropiedad: asociado a bienes comunes), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    cod_destino varchar(5),
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    cod_afecto varchar(5) check (cod_afecto is null or cod_afecto in ('A','N')) comment 'A (afecto), N (no afecto)',
    superficie decimal(10,0),
    anulacion_sobretasa varchar(5) check (anulacion_sobretasa is null or anulacion_sobretasa in ('PE','SI')) comment 'PE (prohibicion de edificar), SI (siniestro)',
    esta_abandonado decimal(1,0),
    eac_base varchar(10),
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    cod_exencion2 varchar(5),
    ano_excencion2 decimal(4,0),
    avaluo_total_anterior decimal(20,2),
    avaluo_exento_anterior decimal(20,2),
    primary key (eac, rol)
);

create table propiedad
(
    rol varchar(15) not null,
    rut varchar(15) not null,
    fecha_inicio datetime not null,
    fecha_fin datetime,
    participacion decimal(2,2) not null,
    primary key (rol, rut, fecha_inicio)
);

create table sim_contribucion
(
    eac varchar(10) not null,
    simulacion decimal(4,0) not null,
    rol varchar(15) not null,
    ano decimal(4,0) not null,
    semestre decimal(1,0) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    contribucion_neta_bam decimal(20,0),
    contribucion_adicional_bam decimal(20,0),
    contribucion_sobretasa_bam decimal(20,0),
    contribucion_total decimal(20,2),
    primary key (eac, simulacion, rol, ano, semestre)
);

create table sim_linea
(
    eac varchar(10) not null,
    simulacion decimal(4,0) not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,
    tipo varchar(5) not null,
    cod_ah varchar(5) not null,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    superficie decimal(10,0) not null,
    frente decimal(8,2) not null,
    fondo decimal(8,0),
    cuoc_frente_fondo decimal(8,3),
    factor_frente_fondo decimal(5,2) not null default 1,
    factor_superficie decimal(5,2) not null default 1,
    factor_frente_fondo_sup decimal(5,2) not null default 1,
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2) not null default 1,
    factor_altura decimal(5,2) not null default 1,
    factor_guia_terreno decimal(5,2) not null default 1,
    factor_terreno decimal(5,2) not null default 1 comment 'Se calcula como funcion de coef frente fondo, coef superficie, coef caso excepcional, coef altura',
    factor_depreciacion decimal(5,3) not null default 1,
    factor_guia_comercial decimal(5,2) not null default 1,
    factor_corrector_comercial decimal(5,2) not null default 1,
    factor_comunal decimal(5,2) not null default 1,
    factor_otros decimal(5,2) not null default 1,
    cod_condicion varchar(5),
    factor_condicion decimal(5,2) not null default 1,
    valor_unitario decimal(5,2),
    avaluo decimal(20,2),
    primary key (eac, simulacion, rol, num_linea)
);

create table sim_participacion_bien_comun
(
    eac varchar(10) not null,
    simulacion decimal(4,0) not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(5,3) not null,
    primary key (eac, simulacion, rol_predio, rol_bien_comun)
);

create table sim_predio
(
    eac varchar(10) not null,
    simulacion decimal(4,0) not null,
    rol varchar(15) not null,
    cod_destino varchar(5) not null,
    superficie decimal(10,0) not null,
    ano_vigencia_desde decimal(4,0) not null,
    ano_vigencia_hasta decimal(4,0) not null,
    piso_maximo decimal(3,0) not null,
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    avaluo_total_anterior decimal(20,2) not null,
    avaluo_exento_anterior decimal(20,2) not null,
    avaluo_exento_anterior_ajustado decimal(20,2) null,
    avaluo_lineas_terreno decimal(20,2),
    avaluo_lineas_construccion decimal(20,2),
    avaluo_global decimal(20,2),
    avaluo_total decimal(20,2),
    avaluo_exento decimal(20,2),
    avaluo_afecto decimal(20,2),
    hay_reavaluo decimal(1,0) not null,
    hay_sobretasa decimal(1,0) not null,
    cuota_comparacion decimal(8,2),
    cuota_base decimal(8,2),
    cuota_sin_benef_alza_gradual decimal(8,2),
    primary key (eac, simulacion, rol)
);

create table sim_predio_compuesto
(
    eac varchar(10) not null,
    simulacion decimal(4,0) not null,
    rol_predio varchar(15) not null,
    rol_parte varchar(15) not null,
    primary key (eac, simulacion, rol_predio, rol_parte)
);

create table simulacion
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    tipo varchar(5) not null check (tipo in ('P','R','T')) comment 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)',
    es_final decimal(1,0) not null,
    descripcion varchar(100) not null,
    fecha_creacion datetime not null,
    fecha_proceso datetime not null,
    tasa_menor decimal(5,3) not null,
    tasa_mayor decimal(5,3) not null,
    cuota_base_minima decimal(8,2) not null,
    ipc_desde_creacion decimal(8,2) not null,
    factor_pc decimal(9,2) not null,
    factor_linea_terreno decimal(5,2) not null,
    factor_linea_construccion decimal(5,2) not null,
    piso_ref decimal(3,0) not null,
    uf decimal(8,2) not null,
    avaluo_exento_hab_anterior decimal(20,2) not null,
    avaluo_cambio_tasa_anterior decimal(20,2) not null,
    avaluo_total_anterior decimal(20,2),
    avaluo_total decimal(20,2),
    variacion_avaluo decimal(5,3),
    avaluo_exento_hab_proyectado decimal(20,2),
    avaluo_cambio_tasa_proyectado decimal(20,2),

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, simulacion),
    unique (eac, _simulacion)
);

create table sobretasa_predio
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    rol varchar(15) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, rol)
);

create table tasa_comuna
(
    eac varchar(10) not null,
    simulacion decimal(4,0),
    cod_comuna varchar(5) not null,
    tasa decimal(5,3) not null,

    -- columnas virtuales para definicion de indice unico
    _simulacion decimal(4,0) generated always as (coalesce(simulacion, -1)),

    unique (eac, _simulacion, cod_comuna)
);
