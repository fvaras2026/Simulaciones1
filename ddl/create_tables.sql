/* drop tables */

drop table if exists sim_contribucion cascade;
drop table if exists sim_linea cascade;
drop table if exists sim_participacion_bien_comun cascade;
drop table if exists sim_predio_compuesto cascade;
drop table if exists sim_predio cascade;
drop table if exists sim_res_comuna_ah_destino cascade;
drop table if exists sim_res_comuna_ah_ubicacion cascade;
drop table if exists sim_res_comuna_ah cascade;

drop table if exists beneficio_adulto_mayor cascade;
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

drop table if exists log cascade;

/* create tables */

create table area_homogenea
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    nombre_ah varchar(100) not null,
    factor decimal(8,2) not null,
    superficie_maxima decimal(12,2) not null,
    valor_uf decimal(8,2) not null,
    primary key (id_simulacion, cod_comuna, cod_ah)
);

create table beneficio_adulto_mayor
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    primary key (id_simulacion, rol)
);

create table calidad
(
    id_simulacion mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor_uf decimal(8,2) not null,
    descripcion varchar(100) not null,
    primary key (id_simulacion, cod_clase, calidad)
);

create table calidad_linea
(
    id_simulacion mediumint not null default -1,
    -- TODO: revisar que cod_comuna, manzana tengan sentido, no parece
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),
    calidad decimal(2,0) not null,

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

create table clase
(
    id_simulacion mediumint not null default -1,
    cod_clase varchar(5) not null,
    tipo varchar(1) not null check (tipo in ('C','S')) comment 'C (construccion), S (suelo)',
    depreciacion decimal(8,4) not null,
    max_depreciacion decimal(8,4) not null,
    descripcion varchar(100) not null,
    primary key (id_simulacion, cod_clase)
);

create table comuna
(
    cod_comuna varchar(5) not null,
    nombre_comuna varchar(100) not null,
    primary key (cod_comuna)
);

create table comuna_grupo_comunal
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_grupo_comunal varchar(5) not null,
    primary key (id_simulacion, cod_comuna, cod_grupo_comunal)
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
    -- tasa_menor decimal(5,3) not null, -- se toma de simulacion (es_final=1)
    -- tasa_mayor decimal(5,3) not null, -- se toma de simulacion (es_final=1)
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
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    cod_exencion varchar(5) not null,
    factor_exencion decimal(4,2) not null,
    primary key (id_simulacion, rol, cod_exencion)
);

create table factor_altura
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6),
    -- cod_ubicacion varchar(5) not null, -- falta constraint con valores (o tabla codigos)
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    -- primary key (eac, simulacion, cod_comuna, cod_ah, cod_ubicacion)
    primary key (id_simulacion, cod_comuna, cod_ah, piso_desde)
);

create table factor_avaluo_global
(
    id_simulacion mediumint not null default -1,
    eac_origen varchar(10) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, eac_origen)
);

create table factor_comercial
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

create table factor_frente_fondo
(
    id_simulacion mediumint not null default -1,
    inicio_cuo decimal(8,3) not null,
    fin_cuo decimal(8,3),
    factor decimal(5,2) not null,
    primary key (id_simulacion, inicio_cuo)
);

create table factor_predio_ah
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    cod_ah varchar(6),
    manzana varchar(5),
    rol varchar(15),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _cod_ah varchar(6) as (coalesce(cod_ah, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    
    unique (id_simulacion, _cod_comuna, _cod_ah, _manzana, _rol)
);

create table factor_superficie
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_desde decimal(8,3) not null,
    superficie_hasta decimal(8,3),
    factor decimal(5,2) not null,
    primary key (id_simulacion, cod_comuna, cod_ah, superficie_desde)
);

create table grupo_comunal
(
    id_simulacion mediumint not null default -1,
    cod_grupo_comunal varchar(5) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, cod_grupo_comunal)
);

create table linea
(
    eac varchar(10) not null,
    rol varchar(15) not null,
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    superficie decimal(11,2),
    frente decimal(8,2) comment 'frente en metros',
    fondo decimal(9,0),
    numero_piso decimal(3,0),
    cod_ah varchar(6),
    cod_destino varchar(5),
    cod_excepcion varchar(5) comment 'cod excepcion terreno',
    factor_excepcion decimal(5,2) default 1 comment 'factor excepcion terreno',
    factor_otros decimal(6,2) not null default 1,
    cod_clase varchar(5),
    calidad decimal(2,0),
    cod_condicion varchar(5),
    factor_condicion decimal(5,2) default 1,
    primary key (eac, rol, tipo, num_linea)
);

create table log
(
    id mediumint not null auto_increment,
    id_simulacion mediumint,
    fecha timestamp(6) not null default current_timestamp(6),
    texto varchar(1000),
    primary key (id)
);

create table mapeo_clase_calidad
(
    id_simulacion_origen mediumint not null,
    cod_clase_origen varchar(5) not null,
    calidad_origen decimal(2,0) not null,
    id_simulacion mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    primary key (id_simulacion_origen, cod_clase_origen, calidad_origen, id_simulacion)
);

create table participacion_bien_comun
(
    eac varchar(10) not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (eac, rol_predio, rol_bien_comun)
);

create table piso_comuna
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    piso decimal(3,0) not null,
    primary key (id_simulacion, cod_comuna)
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
    eac_base varchar(10),
    tipo varchar(5) check (tipo is null or tipo in ('BC','CO','PA','PL','RI','RP')) comment 'BC (bien comun), CO (copropiedad: asociado a bienes comunes), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    cod_destino varchar(5),
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    afecto decimal(1,0),
    superficie decimal(10,0),
    anulacion_sobretasa varchar(5) check (anulacion_sobretasa is null or anulacion_sobretasa in ('PE','SI')) comment 'PE (prohibicion de edificar), SI (siniestro)',
    esta_abandonado decimal(1,0),
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    avaluo_total_anterior decimal(20,0),
    avaluo_exento_anterior decimal(20,0),
    avaluo_global decimal(20,0) not null default 0,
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
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    ano_eac decimal(4,0) not null,
    cuota decimal(3,0) not null,
    ano decimal(4,0) as (ano_eac + truncate((cuota - 1) / 2, 0)),
    semestre decimal(1,0) as (mod(cuota - 1, 2) + 1),
    contribucion_sin_benef_alza_gradual decimal(20,0) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    contribucion_neta_bam decimal(20,0),
    contribucion_adicional_bam decimal(20,0),
    contribucion_sobretasa_bam decimal(20,0),
    contribucion_total decimal(20,0) as (
        least(coalesce(contribucion_neta_bam, contribucion_neta), contribucion_neta)
      + least(coalesce(contribucion_adicional_bam, contribucion_adicional), contribucion_adicional)
      + least(coalesce(contribucion_sobretasa_bam, contribucion_sobretasa), contribucion_sobretasa)
      ),
    primary key (id_simulacion, rol, cuota)
);

create table sim_linea
(
    id_simulacion mediumint not null default -1,
    eac varchar(10) not null,
    rol varchar(15) not null,
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    cod_comuna varchar(5),
    cod_ah varchar(6),
    cod_destino varchar(5),
    cod_clase_catastro varchar(5),
    calidad_catastro decimal(2,0),
    cod_clase_mapeo varchar(5),
    calidad_mapeo decimal(2,0),
    calidad_particular decimal(2,0),
    cod_clase varchar(5) as (coalesce(cod_clase_mapeo, cod_clase_catastro)),
    calidad decimal(2,0) as (coalesce(calidad_particular, calidad_mapeo, calidad_catastro)),
    superficie decimal(11,2) not null,
    numero_piso decimal(3,0),
    frente decimal(8,2),
    fondo decimal(9,0) as (case when tipo in ('TA', 'TN') and frente > 0 then superficie / frente else 0 end),
    fondo_externo decimal(9,0),
    cuoc_frente_fondo decimal(8,3) as (case when tipo in ('TA', 'TN') and fondo > 0 then frente / fondo else 0 end),
    
    -- factores lineas terreno
    factor_frente_fondo decimal(5,2) not null default 1,
    factor_superficie_general decimal(5,2) not null default 1,
    factor_superficie_particular decimal(5,2),
    factor_superficie decimal(5,2) as (coalesce(factor_superficie_particular, factor_superficie_general)),
    factor_frente_fondo_sup decimal(5,2) as (factor_frente_fondo * factor_superficie),
    cod_excepcion_catastro varchar(5),
    factor_excepcion_catastro decimal(4,2) not null default 1,
    cod_excepcion_catastro_rev varchar(5) as (
        case when cod_excepcion_catastro in ('19','20','25','26','27','28','29','30','31','32','33','34','35','36','37','38',
                                             '55','56','57','58','59','60','61','62','63','66','67','68','69','70','74',
                                             '81','82','83','84','91','92')
            then '99' else cod_excepcion_catastro end),
    factor_excepcion_catastro_rev decimal(4,2) as (
        case when cod_excepcion_catastro in ('19','20','25','26','27','28','29','30','31','32','33','34','35','36','37','38',
                                             '55','56','57','58','59','60','61','62','63','66','67','68','69','70','74',
                                             '81','82','83','84','91','92')
            then 1 else factor_excepcion_catastro end),
    cod_excepcion_particular varchar(5),
    factor_excepcion_particular decimal(4,2),
    cod_excepcion varchar(5) as (coalesce(cod_excepcion_particular, cod_excepcion_catastro_rev)),
    factor_excepcion decimal(4,2) as (coalesce(factor_excepcion_particular, factor_excepcion_catastro_rev)),
    factor_altura decimal(5,2) not null default 1,
    factor_comuna_ah decimal(5,2) not null default 1,
    factor_guia_terreno decimal(5,2) not null default 1,
    factor_terreno decimal(5,2) as (case when factor_excepcion > 1 
                                         then factor_excepcion * factor_altura 
                                         else least(factor_excepcion, factor_frente_fondo_sup) * factor_altura end),

    -- factores lineas construccion
    factor_depreciacion decimal(5,3) not null default 1,
    factor_guia_comercial decimal(5,2) not null default 1,
    factor_corrector_comercial decimal(5,2) not null default 1,
    factor_comunal decimal(5,2) not null default 1,
    factor_otros decimal(6,2) not null default 1,
    cod_condicion varchar(5),
    factor_condicion decimal(5,2) not null default 1,
    -- valor_unitario_uf decimal(10,2),
    valor_unitario decimal(10,2),
    avaluo_calculado decimal(20,0) as (case when tipo = 'CO' then valor_unitario
                                                                * superficie
                                                                * factor_depreciacion
                                                                * factor_guia_comercial
                                                                * factor_corrector_comercial
                                                                * factor_comunal
                                                                * factor_condicion
                                                                * factor_otros
                                                             else valor_unitario 
                                                                * superficie 
                                                                * factor_guia_terreno 
                                                                * factor_terreno 
                                      end),
    avaluo_externo decimal(20,0),
    avaluo decimal(20,0) as (coalesce(avaluo_externo, avaluo_calculado)),
    primary key (id_simulacion, rol, tipo, num_linea)
);

create table sim_participacion_bien_comun
(
    id_simulacion mediumint not null default -1,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (id_simulacion, rol_predio, rol_bien_comun)
);

create table sim_predio
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    eac_base varchar(10),
    tipo varchar(5) check (tipo is null or tipo in ('BC','CO','PA','PL','RI','RP')) comment 'BC (bien comun), CO (copropiedad: asociado a bienes comunes), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    cod_comuna varchar(5) not null,
    manzana varchar(5) not null,
    num_predio varchar(5) not null,
    cod_destino varchar(5) not null,
    superficie decimal(10,0) not null,
    ano_vigencia_desde decimal(4,0) not null,
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0) not null,
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    factor_exencion1 decimal(4,2) not null default 0,
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    factor_exencion2 decimal(4,2) not null default 0,
    cod_exencion_particular varchar(5), -- se obtiene de exencion_predio
    factor_exencion_particular decimal(4,2), -- se obtiene de exencion_predio
    factor_exencion decimal(4,2) as (
        greatest(factor_exencion1, factor_exencion2, coalesce(factor_exencion_particular, 0))),
    cod_exencion varchar(5) as (
        case factor_exencion
             when 0 then null
             when factor_exencion1 then cod_exencion1
             when factor_exencion2 then cod_exencion2
             when factor_exencion_particular then cod_exencion_particular
             else null
        end),
    tasa_menor_anterior decimal(5,3) not null,
    tasa_mayor_anterior decimal(5,3) not null,
    tasa_menor decimal(5,3) not null,
    tasa_mayor decimal(5,3) not null,
    avaluo_total_anterior decimal(20,0) not null,
    avaluo_exento_anterior decimal(20,0) not null,
    afecto_anterior decimal(1,0) as (case when avaluo_total_anterior > avaluo_exento_anterior then 1 else 0 end),
    avaluo_exento_comuna_anterior decimal(20,0) not null default 0,
    avaluo_exento_factor_anterior decimal(20,0) as (
        case when tipo != 'BC' then coalesce(factor_exencion * avaluo_total_anterior, 0)
             else 0
        end),
    avaluo_exento_partes_anterior decimal(20,0) not null default 0,
    avaluo_exento_habita_anterior decimal(20,0) not null default 0,
    avaluo_exento_anterior_ajustado decimal(20,0) as (
        greatest(avaluo_exento_comuna_anterior,
                 avaluo_exento_factor_anterior,
                 avaluo_exento_partes_anterior,
                 avaluo_exento_habita_anterior)),
    avaluo_lineas_terreno decimal(20,0) not null default 0,
    avaluo_lineas_construccion decimal(20,0) not null default 0,
    avaluo_global decimal(20,0) not null default 0,
    factor_avaluo_global decimal(5,2) not null default 0,
    avaluo_partes decimal(20,0) not null default 0,
    avaluo_bienes_comunes decimal(20,0) not null default 0,
    avaluo_total decimal(20,0) as (
          avaluo_lineas_terreno 
        + avaluo_lineas_construccion
        + avaluo_global * factor_avaluo_global
        + avaluo_partes
        + avaluo_bienes_comunes),
    avaluo_exento_comuna decimal(20,0) not null default 0,
    avaluo_exento_factor decimal(20,0) as (
        case when tipo != 'BC' then coalesce(factor_exencion * avaluo_total, 0)
             else 0
        end),
    avaluo_exento_partes decimal(20,0) not null default 0,
    avaluo_exento_habitacional decimal(20,0) not null default 0,
    avaluo_exento decimal(20,0) as (
        greatest(avaluo_exento_comuna,
                 avaluo_exento_factor,
                 avaluo_exento_partes,
                 avaluo_exento_habitacional)),
    avaluo_afecto decimal(20,0) as (avaluo_total - avaluo_exento),
    afecto decimal(1,0) as (case when avaluo_afecto > 0 then 1 else 0 end),
    hay_reavaluo decimal(1,0) not null,
    hay_sobretasa decimal(1,0) not null,
    cuota_comparacion decimal(20,0),
    cuota_base decimal(20,0),
    cuota_sin_benef_alza_gradual decimal(20,0),
    primary key (id_simulacion, rol)
);

create table sim_predio_compuesto
(
    id_simulacion mediumint not null default -1,
    rol_predio varchar(15) not null,
    rol_parte varchar(15) not null,
    primary key (id_simulacion, rol_predio, rol_parte)
);

create table sim_res_comuna_ah
(
    id_simulacion mediumint not null default -1,
    tipo varchar(1) not null default 'S' check (tipo in ('A', 'S')), -- Anterior, Simulacion
    cod_comuna varchar(5),
    cod_ah varchar(6),
    factor_altura decimal(5,2),
    num_predios_afectos decimal(10,0) not null,
    num_predios_exentos decimal(10,0) not null,
    num_predios decimal(10,0) as (num_predios_afectos + num_predios_exentos),
    num_predios_benef_alza_gradual decimal(10,0),
    num_predios_ajuste_automatico decimal(10,0), -- que es?
    num_predios_ajuste_excepcional decimal(10,0),
    num_predios_coeficiente_guia decimal(10,0),
    num_predios_rango_ah decimal(10,0), -- que es?
    num_predios_afectos_f_altura decimal(10,0),
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo_total decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    avaluo decimal(20,0) as (avaluo_total - avaluo_exento),
    avaluo_desc_ajuste_excepcional decimal(20,0),
    avaluo_desc_ajuste_centralizado decimal(20,0), -- que es?
    contribucion decimal(20,0) not null,
    cuota_promedio_afectos decimal(10,0) not null,
    cuota_promedio decimal(10,0) not null,

    -- numero de pisos maximo y minimo de las construcciones del area homogenea
    -- numero de predios sobre y bajo el parametro de numero de pisos definido

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _cod_ah varchar(6) as (coalesce(cod_ah, '_')),
    
    unique (id_simulacion, tipo, _cod_comuna, _cod_ah)
);

create table sim_res_comuna_ah_destino
(
    id_simulacion mediumint not null default -1,
    tipo varchar(1) not null default 'S' check (tipo in ('A', 'S')), -- Anterior, Simulacion
    cod_comuna varchar(5),
    cod_ah varchar(6),
    cod_destino varchar(5) not null, -- se requiere para destinos C, H, I, W
    num_predios decimal(10,0),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _cod_ah varchar(6) as (coalesce(cod_ah, '_')),
    
    unique (id_simulacion, tipo, _cod_comuna, _cod_ah, cod_destino)
);

create table sim_res_comuna_ah_ubicacion
(
    id_simulacion mediumint not null default -1,
    tipo varchar(1) not null default 'S' check (tipo in ('A', 'S')), -- Anterior, Simulacion
    cod_comuna varchar(5),
    cod_ah varchar(6),
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    num_predios decimal(10,0),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _cod_ah varchar(6) as (coalesce(cod_ah, '_')),
    
    unique (id_simulacion, tipo, _cod_comuna, _cod_ah, cod_ubicacion)
);

create table simulacion
(
    id mediumint not null auto_increment,
    eac varchar(10) not null,
    origen varchar(5) not null default 'A' check (origen in ('A','I')), -- Avaluaciones, Informatica
    simulacion decimal(4,0) not null default -1,
    tipo varchar(5) not null check (tipo in ('P','R','T')) comment 'P (con poblamiento), R (con refresco), T (solo modificacion de tasas)',
    es_final decimal(1,0) not null,
    descripcion varchar(100) not null,
    fecha_creacion datetime not null,
    fecha_proceso datetime not null,
    max_incremento_cuota_1 decimal(5,3) not null,         -- 0.25
    max_incremento_cuota_anual decimal(5,3) not null,     -- 0.1
    factor_contribucion_adicional decimal(7,5) not null,  -- 0.00025
    tasa_menor decimal(5,3) not null,
    tasa_mayor decimal(5,3) not null,
    cuota_base_minima decimal(8,2) not null,
    ipc_desde_creacion decimal(8,2) not null,
    factor_pc decimal(9,2) not null,
    factor_linea_terreno decimal(5,2) not null,
    factor_linea_construccion decimal(5,2) not null,
    piso_ref decimal(3,0) not null,
    uf decimal(8,2) not null,
    avaluo_exento_hab_anterior decimal(20,0) not null,
    avaluo_cambio_tasa_anterior decimal(20,0) not null,
    avaluo_total_anterior decimal(20,0),
    avaluo_total decimal(20,0),
    variacion_avaluo decimal(5,3) as (case when avaluo_total_anterior = 0 then 0 else avaluo_total / avaluo_total_anterior end),
    avaluo_exento_hab_proyectado decimal(20,0) as (variacion_avaluo * avaluo_exento_hab_anterior),
    avaluo_cambio_tasa_proyectado decimal(20,0) as (variacion_avaluo * avaluo_cambio_tasa_anterior),
    primary key (id),
    unique (eac, origen, simulacion)
);

create table sobretasa_predio
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_simulacion, rol)
);

create table stg_contribucion -- BRMAECONTOT
(
    cnt_comuna_actual varchar(5),
    cnt_manzana_actual varchar(5),
    cnt_predio_actual varchar(5),
    cnt_pre_avl_total decimal(20,0),
    cnt_pre_avl_exento decimal(20,0),
    cnt_pre_avl_afecto decimal(20,0),
    cnt_pre_avl_exe_ajus decimal(20,0),
    cnt_reav_avl_total decimal(20,0),
    cnt_reav_avl_exento decimal(20,0),
    cnt_reav_avl_afecto decimal(20,0),
    cnt_pre_neta decimal(20,0),
    cnt_pre_adic decimal(20,0),
    cnt_pre_sobretasa decimal(20,0),
    cnt_pre_st_0275 decimal(20,0),
    cnt_pre_cuota_compara decimal(20,0),
    cnt_pre_cbase decimal(20,0),
    cnt_ind_cbase decimal(20,0),
    cnt_pre_tot_pago decimal(20,0),
    cnt_pre_concepto varchar(1),
    cnt_reav1_neta decimal(20,0),
    cnt_reav1_adic decimal(20,0),
    cnt_reav1_sobretasa decimal(20,0),
    cnt_reav1_tot_sinb decimal(20,0),
    cnt_reav1_tot_pago decimal(20,0),
    cnt_reav1_concepto varchar(1),
    cnt_reav2_neta decimal(20,0),
    cnt_reav2_adic decimal(20,0),
    cnt_reav2_sobretasa decimal(20,0),
    cnt_reav2_tot_sinb decimal(20,0),
    cnt_reav2_tot_pago decimal(20,0),
    cnt_reav2_concepto varchar(1),
    cnt_cod_dst varchar(1),
    cnt_cod_ubi varchar(1),
    cnt_ano_termex decimal(4,0),
    cnt_simu varchar(2),
    cnt_si_sne varchar(1),
    cnt_afec_cofcom varchar(1),
    cnt_si_dfl2 varchar(1),
    cnt_futuras varchar(1),
    cnt_area_homog varchar(6),
    cnt_asociado varchar(1),
    cnt_padre varchar(1),
    cnt_tipo_carta varchar(1),
    cnt_eac_origen varchar(2),
    cnt_ah_origen varchar(6),
    cnt_contrib_bam decimal(20,0),
    cnt_cod_exe_1 varchar(3),
    cnt_ano_term_cod_1 decimal(4,0),
    cnt_cod_exe_2 varchar(3),
    cnt_ano_term_cod_2 decimal(4,0),
    cnt_num_rut varchar(8),
    cnt_dv_rut varchar(1),
    cnt_comuna_cnp varchar(5),
    cnt_manzana_cnp varchar(5),
    cnt_predio_cnp varchar(5)
);

create table stg_linea -- BRMAELINPRE
(
    dec_cmn_cnp varchar(5),
    dec_mnz_cnp varchar(5),
    dec_prd_cnp varchar(5),
    dec_cod_eac varchar(2),
    dec_tipo_lin varchar(1),
    dec_nro decimal(4,0),
    dec_avaluo decimal(20,0),
    dec_cod_cls_cons varchar(2),
    dec_cod_cld_cons varchar(1),
    dec_ano_cons decimal(4),
    dec_sup_vol varchar(7),
    dec_nro_piso varchar(3),
    dec_cfc_gui_cmr decimal(6,2),
    dec_cfc_crr_cmr decimal(6,2),
    dec_cfc_otro decimal(6,2),
    dec_cfc_dep decimal(6,3),
    dec_cod_dst varchar(1),
    dec_cod_cnd_esp varchar(2),
    dec_cod_est_cons_agr varchar(1),
    des_sup decimal(11,2),
    des_tipo_lna_trr varchar(1),
    des_cod_sec_cmn_agr varchar(2),
    des_cod_tip_exn varchar(3),
    des_cod_suelo varchar(3),
    det_cfc_gui decimal(5,2),
    det_cfc_crr decimal(5,2),
    det_frn decimal(6,2),
    det_fondo varchar(9),
    det_ind_geo varchar(1),
    det_cfc_uso_exclu decimal(5,2),
    det_cod_ah varchar(6),
    det_aj_sup decimal(4,2),
    det_aj_ff decimal(4,2),
    det_aj_alt decimal(4,2),
    det_aj_fac_excep decimal(4,2),
    det_aj_cod_excep varchar(2)
);

create table stg_predio -- BRMAEPREEAC
(
    de_cmn_cnp varchar(5),
    de_mnz_cnp varchar(5),
    de_prd_cnp varchar(5),
    de_cod_eac varchar(2),
    de_cod_dst varchar(1),
    de_cod_per_vgn_ini varchar(5),
    de_cod_per_vgn_fin varchar(5),
    de_ubc varchar(1),
    de_mon_avl_tot decimal(20,0),
    de_mon_avl_exe decimal(20,0),
    de_tip_avl_exe varchar(1),
    de_mon_avl_ter decimal(20,0),
    de_mon_avl_con decimal(20,0),
    de_cod_exen_1 varchar(3),
    de_cod_exen_2 varchar(3),
    de_ano_ter_exen_1 decimal(4,0),
    de_ano_ter_exen_2 decimal(4,0),
    de_cod_grp_cmn_excep varchar(1),
    de_otro varchar(4),
    de_ind_es_bcm varchar(1),
    de_ind_tiene_bcm varchar(1),
    de_ind_prd_padre varchar(1),
    de_eac_padre varchar(2),
    de_rol_cnp_padre varchar(15),
    de_tot_unid_padre decimal(4,0),
    de_tot_unid_bc1 decimal(4,0),
    de_tot_unid_bc2 decimal(4,0),
    de_tip_anul_sobret varchar(1),
    de_mon_avl_glo decimal(20,0),
    de_mon_avl_glo_ant decimal(20,0),
    de_area_homogenea varchar(6),
    de_ind_abandono varchar(1),
    de_per_ini_stasa varchar(5),
    de_ia_per_term varchar(5),
    porc_exe_1 decimal(9,3),
    porc_exe_2 decimal(9,3),
    de_piso_max decimal(3,0),
    de_marca_mun varchar(3),
    de_sup_terreno decimal(12,2)
);

create table tasa_comuna
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    tasa decimal(5,3) not null,
    primary key (id_simulacion, cod_comuna)
);
