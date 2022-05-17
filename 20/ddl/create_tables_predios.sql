use avaluo20;

/* drop tables */

drop table if exists contribucion cascade;
drop table if exists eac cascade;
drop table if exists eac_base cascade;
drop table if exists linea cascade;
drop table if exists participacion_bien_comun cascade;
drop table if exists predio cascade;
drop table if exists rol_cambio_comuna cascade;
drop table if exists simulacion cascade;

/* create tables */

create table contribucion
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,            -- rol cnp
    cod_comuna varchar(5) not null,      -- comuna actual
    manzana varchar(5) not null,         -- manzana actual
    num_predio varchar(5) not null,      -- predio actual
    ano_vigencia_desde decimal(4,0),
    cod_destino varchar(5) not null,

    avaluo_total_anterior decimal(20,0),
    avaluo_exento_anterior decimal(20,0),
    avaluo_exento_anterior_ajustado decimal(20,0),
    avaluo_afecto_anterior decimal(20,0),

    avaluo_total decimal(20,0),
    avaluo_exento decimal(20,0),
    avaluo_afecto decimal(20,0),

    cuota_neta_anterior decimal(20,0),
    cuota_adicional_anterior decimal(20,0),
    cuota_sobretasa_anterior decimal(20,0),
    cuota_sobretasa_0275_anterior decimal(20,0),
    cuota_comparacion decimal(20,0),
    cuota_base_anterior decimal(20,0),
    cuota_base_anterior_ind decimal(20,0), -- indicador cuota base (1=normal, 2=ficticio, 3=BAM)
    cuota_anterior decimal(20,0),          -- total a pagar
    concepto_giro_anterior varchar(1),     -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)

    hay_sobretasa decimal(1,0),

    cuota_sin_benef_alza_gradual decimal(20,0) not null,
    cuota_adicional decimal(20,0) not null,

    cuota_sobretasa_calc decimal(20,0) as (
        case when hay_sobretasa = 1 then cuota_sin_benef_alza_gradual else 0 end),
    cuota_sobretasa_ext decimal(20,0),
    cuota_sobretasa decimal(20,0) as (coalesce(cuota_sobretasa_ext, cuota_sobretasa_calc)),

    cuota_neta_bam decimal(20,0),
    cuota_adicional_bam decimal(20,0),
    cuota_sobretasa_bam decimal(20,0),

    cuota_neta1_calc decimal(20,0) as (    
        least(cuota_sin_benef_alza_gradual, cuota_base_anterior * 1.25)),

    bam_aplica decimal(1,0) as (
        case 
            when cuota_neta_bam is null and cuota_adicional_bam is null and cuota_sobretasa_bam is null then
                 0
            when cuota_neta1_calc + cuota_adicional + cuota_sobretasa <=
                 coalesce(cuota_neta_bam, 0) + coalesce(cuota_adicional_bam, 0) + coalesce(cuota_sobretasa_bam, 0) then
                 0
            else 1 
        end),

    cuota_neta1_ext decimal(20,0),
    cuota_neta1 decimal(20,0) as (
        coalesce(cuota_neta1_ext, 
                 case when bam_aplica = 1 then cuota_neta_bam else cuota_neta1_calc end)),

    cuota1_concepto varchar(1), -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)

    cuota1_calc decimal(20,0) as (
        case when cuota_neta_bam is null and cuota_adicional_bam is null and cuota_sobretasa_bam is null then
            cuota_neta1 + cuota_adicional + cuota_sobretasa
        else
            least(cuota_neta1 + cuota_adicional + cuota_sobretasa,
                  coalesce(cuota_neta_bam, 0) + coalesce(cuota_adicional_bam, 0) + coalesce(cuota_sobretasa_bam, 0))
        end),
    cuota1_ext decimal(20,0),
    cuota1 decimal(20,0) as (coalesce(cuota1_ext, cuota1_calc)),

    cuota_neta2_calc decimal(20,0) as (
           least(cuota_sin_benef_alza_gradual, cuota_neta1 * 1.1)), 
    cuota_neta2_ext decimal(20,0),
    cuota_neta2 decimal(20,0) as (coalesce(cuota_neta2_ext, cuota_neta2_calc)),

    cuota2_concepto varchar(1), -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)
    
    cuota2_calc decimal(20,0) as (cuota_neta2 + cuota_sobretasa),
    cuota2_ext decimal(20,0),
    cuota2 decimal(20,0) as (coalesce(cuota2_ext, cuota2_calc)),

    cuota_neta8_calc decimal(20,0) as (
           least(cuota_sin_benef_alza_gradual, cuota_neta1 * power(1.1, 7))), 
    cuota_neta8_ext decimal(20,0),
    cuota_neta8 decimal(20,0) as (coalesce(cuota_neta8_ext, cuota_neta8_calc)),
    
    cuota8_calc decimal(20,0) as (cuota_neta8 + cuota_sobretasa),
    cuota8_ext decimal(20,0),
    cuota8 decimal(20,0) as (coalesce(cuota8_ext, cuota8_calc)),
    
    es_afecto decimal(1,0) as (case when cuota1 > 0 then 1 else 0 end),
    
    primary key (id_simulacion, rol)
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
    ipc decimal(8,2) not null,
    factor_actualizacion decimal(7,6),
    primary key (eac, eac_base)
);

create table linea
(
    id_simulacion mediumint not null default -1,
    eac varchar(10) not null,
    eac_base varchar(10) not null,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    cod_ah varchar(6),
    superficie_maxima_ah decimal(12,2),
    cod_destino_predio varchar(5),
    cod_destino varchar(5),
    
    cod_clase_catastro varchar(5),
    cod_clase_mapeo varchar(5),
    cod_clase varchar(5) as (trim(coalesce(cod_clase_mapeo, cod_clase_catastro))), -- trim mientras no reponemos las FK

    calidad_catastro decimal(2,0),
    calidad_mapeo decimal(2,0),
    calidad_ext decimal(2,0),
    calidad decimal(2,0) as (coalesce(calidad_ext, calidad_mapeo, calidad_catastro)),

    superficie decimal(11,2) not null,
    numero_piso decimal(3,0),
    frente decimal(8,2),
    
    fondo_calc decimal(9,0) as (case when tipo in ('TA', 'TN') and frente > 0 then greatest(superficie / frente, 1) else 0 end),
    fondo_ext decimal(9,0),
    fondo decimal(9,0) as (coalesce(fondo_ext, fondo_calc)),

    cuoc_frente_fondo decimal(8,3) as (case when tipo in ('TA', 'TN') and fondo > 0 then frente / fondo else 0 end),

    /*    
    -- de acuerdo a resolucion 28, anexo 2
    coef_corrector_frente_fondo decimal(8,2) as (
        case when 0.33 <= cuoc_frente_fondo then 1.0
             when 0.2  <= cuoc_frente_fondo then 0.9
             else 0.8
        end),

    -- de acuerdo a resolucion 28, anexo 2
    coef_corrector_frente_fondo decimal(8,2) as (
        case when superficie <= superficie_maxima_ah then 1.0
             when superficie <= 10 * superficie_maxima_ah then 0.8
             when superficie <= 20 * superficie_maxima_ah then 0.7
             when superficie <= 30 * superficie_maxima_ah then 0.6
             when superficie <= 40 * superficie_maxima_ah then 0.5
             else 0.4
        end),
    */

    -- factores lineas terreno
    factor_frente_fondo decimal(5,2) not null default 1,

    factor_superficie_general decimal(5,2) not null default 1,
    factor_superficie_particular decimal(5,2),
    factor_superficie decimal(5,2) as (coalesce(factor_superficie_particular, factor_superficie_general)),

    factor_frente_fondo_sup decimal(5,2) as (factor_frente_fondo * factor_superficie),

    cod_excepcion_catastro varchar(5),
    cod_excepcion_catastro_rev varchar(5) as (
        case when cod_excepcion_catastro in ('19','20','25','26','27','28','29','30','31','32','33','34','35','36','37','38',
                                             '55','56','57','58','59','60','61','62','63','66','67','68','69','70','74',
                                             '81','82','83','84','91','92')
             then '99' else cod_excepcion_catastro end),
    cod_excepcion_ext varchar(5),
    cod_excepcion varchar(5) as (coalesce(cod_excepcion_ext, cod_excepcion_catastro_rev)),

    factor_excepcion_catastro decimal(4,2),
    factor_excepcion_catastro_rev decimal(4,2) as (
        case when cod_excepcion_catastro in ('19','20','25','26','27','28','29','30','31','32','33','34','35','36','37','38',
                                             '55','56','57','58','59','60','61','62','63','66','67','68','69','70','74',
                                             '81','82','83','84','91','92')
             then 1 else factor_excepcion_catastro end),
    factor_excepcion_ext decimal(4,2),
    factor_excepcion decimal(4,2) as (coalesce(factor_excepcion_ext, factor_excepcion_catastro_rev, 1)),

    factor_altura decimal(5,2) not null default 1,
    factor_comuna_ah decimal(5,2) not null default 1,
    factor_guia_terreno decimal(5,2) not null default 1,

    -- coeficiente_corrector
    factor_terreno_calc decimal(5,2) as (case when factor_excepcion > 1 
                                             then factor_excepcion * factor_altura 
                                             else least(factor_excepcion, factor_frente_fondo_sup) * factor_altura end),
    factor_terreno_ext decimal(5,2),
    factor_terreno decimal(5,2) as (coalesce(factor_terreno_ext, factor_terreno_calc)),

    -- factores lineas construccion
    factor_depreciacion decimal(6,3) not null default 1,
    factor_guia_comercial decimal(6,2) not null default 1,
    factor_corrector_comercial decimal(6,2) not null default 1,
    factor_comunal decimal(5,2) not null default 1,
    factor_otros decimal(6,2) not null default 1,
    cod_condicion varchar(5),
    factor_condicion decimal(5,2) not null default 1,
    valor_unitario decimal(10,0),
    
    avaluo_calc decimal(20,0) as (case when tipo = 'CO' then valor_unitario
                                                           * superficie
                                                           * coalesce(factor_depreciacion, 1)
                                                           * coalesce(factor_guia_comercial, 1)
                                                           * coalesce(factor_corrector_comercial, 1)
                                                           * coalesce(factor_comunal, 1)
                                                           * coalesce(factor_condicion, 1)
                                                           * coalesce(factor_otros, 1)
                                                        else valor_unitario 
                                                           * superficie 
                                                           * coalesce(factor_guia_terreno, 1)
                                                           * coalesce(factor_terreno, 1)
                                 end),
    avaluo_ext decimal(20,0),
    avaluo decimal(20,0) as (coalesce(avaluo_ext, avaluo_calc)),

    -- datos de archivo de simulaciones aun no manejados    
    dec_cod_est_cons_agr varchar(1),
    des_tipo_lna_trr varchar(1),
    des_cod_sec_cmn_agr varchar(2),
    des_cod_tip_exn varchar(3),
    des_cod_suelo varchar(3),
    det_ind_geo varchar(1),
    det_cfc_uso_exclu decimal(5,2),
    
    primary key (id_simulacion, rol, tipo, num_linea)
);

create table participacion_bien_comun
(
    id_simulacion mediumint not null default -1,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (id_simulacion, rol_predio, rol_bien_comun)
);

create table predio
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    rol_padre varchar(15),
    direccion varchar(100),
    eac_base varchar(10),
    tipo varchar(5) check (tipo is null or tipo in ('BC','CO','PA','PL','RI','RP')) comment 'BC (bien comun), CO (copropiedad: asociado a bienes comunes), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    superficie decimal(10,0) not null,
    superficie_partes decimal(11,2),
    superficie_agregada decimal(11,2) as (coalesce(superficie_partes, superficie)),
    ano_vigencia_desde decimal(4,0) /* not null */,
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
    otro varchar(4),
    
    tasa_menor_anterior decimal(5,3) not null,
    tasa_mayor_anterior decimal(5,3) not null,
    tasa_menor decimal(5,3) not null,
    tasa_mayor decimal(5,3) not null,

    -- datos de linea de terreno
    cod_ah varchar(6), -- ah de linea de terreno, de parte, o de bien comun
    factor_altura decimal(5,2),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),

    -- datos bien comun
    rol_bc varchar(15),
    factor_prorrateo_bc decimal(8,6),
    avaluo_bc decimal(20,0),
    avaluo_bc_prorrateado decimal(20,0),
    
    avaluo_terreno_anterior decimal(20,0),
    avaluo_construccion_anterior decimal(20,0),

    avaluo_total_anterior_calc decimal(20,0) not null,
    avaluo_total_anterior_ext decimal(20,0),
    avaluo_total_anterior decimal(20,0) as (coalesce(avaluo_total_anterior_ext, avaluo_total_anterior_calc)),

    avaluo_exento_comuna_anterior decimal(20,0) not null default 0,
    avaluo_exento_factor_anterior decimal(20,0) as (
        case when tipo != 'BC' then coalesce(factor_exencion * avaluo_total_anterior, 0)
             else 0
        end),
    avaluo_exento_partes_anterior decimal(20,0) not null default 0,
    avaluo_exento_habita_anterior decimal(20,0) not null default 0,
    avaluo_exento_anterior_calc decimal(20,0) as (
        greatest(avaluo_exento_comuna_anterior,
                 avaluo_exento_factor_anterior,
                 avaluo_exento_partes_anterior,
                 avaluo_exento_habita_anterior)),
    avaluo_exento_anterior_ext decimal(20,0),
    avaluo_exento_anterior decimal(20,0) as (coalesce(avaluo_exento_anterior_ext, avaluo_exento_anterior_calc)),

    avaluo_terreno decimal(20,0) not null default 0,
    avaluo_construccion decimal(20,0) not null default 0,
    avaluo_global decimal(20,0) not null default 0,
    factor_avaluo_global decimal(5,2) not null default 0,
    avaluo_partes decimal(20,0) not null default 0,
    avaluo_bienes_comunes decimal(20,0) not null default 0,
    avaluo_total_calc decimal(20,0) as (
          avaluo_terreno 
        + avaluo_construccion
        + avaluo_global * factor_avaluo_global
        + avaluo_partes
        + avaluo_bienes_comunes),
    avaluo_total_ext decimal(20,0),
    avaluo_total decimal(20,0) as (coalesce(avaluo_total_ext, avaluo_total_calc)),
    
    avaluo_exento_comuna decimal(20,0) not null default 0,
    avaluo_exento_factor decimal(20,0) as (
        case when tipo != 'BC' then coalesce(factor_exencion * avaluo_total, 0)
             else 0
        end),
    avaluo_exento_partes decimal(20,0) not null default 0,
    avaluo_exento_habitacional decimal(20,0) not null default 0,
    avaluo_exento_total decimal(20,0) not null default 0,
    avaluo_exento_calc decimal(20,0) as (
        greatest(avaluo_exento_comuna,
                 avaluo_exento_factor,
                 avaluo_exento_partes,
                 avaluo_exento_habitacional,
                 avaluo_exento_total)),
    avaluo_exento_ext decimal(20,0),
    avaluo_exento decimal(20,0) as (coalesce(avaluo_exento_ext, avaluo_exento_calc)),

    avaluo_afecto decimal(20,0) as (avaluo_total - avaluo_exento),
    afecto decimal(1,0) as (case when avaluo_afecto > 0 then 1 else 0 end),

    hay_reavaluo decimal(1,0) not null,
    anulacion_sobretasa varchar(5),
    tipo_abandono varchar(5),
    inicio_sobretasa decimal(5,0),
    fin_sobretasa decimal(5,0),
    hay_sobretasa decimal(1,0),
    cuota_comparacion decimal(20,0),
    cuota_base decimal(20,0),
    cuota_sin_benef_alza_gradual decimal(20,0),
    primary key (id_simulacion, rol)
);

create table rol_cambio_comuna
(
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

create table simulacion
(
    id mediumint not null auto_increment,

    -- id simulacion avaluo, en caso que se trate de una simulacion de tasas de contribuciones
    id_simulacion_avaluo mediumint,

    -- simulacion informatica, o identificador logico interno si es de avaluaciones
    simulacion decimal(4,0) not null default -1,

    eac varchar(10) not null,
    
    origen varchar(5) not null default 'A', 
        -- A: Avaluaciones
        -- C: Catastro (no es simulacion, sino reavaluo anterior)
        -- I: Informatica
        -- T: cambio de Tasas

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
    factor_r decimal(3,1) not null default 1,
    piso_ref decimal(3,0) not null,
    uf decimal(8,2) not null,
    avaluo_exento_hab_anterior decimal(20,0) not null,
    avaluo_cambio_tasa_anterior decimal(20,0) not null,
    avaluo_total_anterior decimal(20,0),
    avaluo_total decimal(20,0),
    variacion_avaluo decimal(5,3) as (case when avaluo_total_anterior = 0 then 0 else avaluo_total / avaluo_total_anterior end),

    avaluo_exento_hab_calc decimal(20,0) as (variacion_avaluo * avaluo_exento_hab_anterior),
    avaluo_exento_hab_ext decimal(20,0),
    avaluo_exento_hab decimal(20,0) as (coalesce(avaluo_exento_hab_ext, avaluo_exento_hab_calc)),

    avaluo_cambio_tasa_calc decimal(20,0) as (variacion_avaluo * avaluo_cambio_tasa_anterior),
    avaluo_cambio_tasa_ext decimal(20,0),
    avaluo_cambio_tasa decimal(20,0) as (coalesce(avaluo_cambio_tasa_ext, avaluo_cambio_tasa_calc)),

    avaluo_no_agricola_exencion_total decimal(20,0), -- monto para exencion total, ley 17.235
    
    primary key (id),
    unique (eac, origen, simulacion)
);
