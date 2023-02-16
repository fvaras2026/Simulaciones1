/* drop tables */

drop table if exists sim_contribucion cascade;
drop table if exists sim_linea cascade;
drop table if exists sim_participacion_bien_comun cascade;
drop table if exists sim_predio_compuesto cascade;
drop table if exists sim_predio cascade;
drop table if exists sim_res_comuna_ah_destino cascade;
drop table if exists sim_res_comuna_ah_ubicacion cascade;
drop table if exists sim_res_comuna_ah cascade;

/* create tables */

create table sal_contribucion(
    id_simulacion_avaluo mediumint not null,
    id_simulacion_contrib mediumint not null,
    simulacion_avaluo varchar(4) not null,
    simulacion_contrib varchar(4) not null,
    tiempo varchar(10) not null,
    rol varchar(15) not null,
    rol_cnp varchar(15) not null,
    eac_base varchar(10),
    tipo varchar(5),
    cod_comuna varchar(5),
    comuna varchar(100),
    cod_direccion_regional varchar(5),
    direccion_regional varchar(100),
    superficie_anterior decimal(10),
    superficie decimal(10),
    cod_ah_anterior varchar(6),
    superficie_maxima_ah_anterior decimal(12,2),
    cod_ah varchar(6),
    superficie_maxima_ah decimal(12,2),
    manzana varchar(5),
    num_predio varchar(5),
    cod_destino varchar(5),
    destino varchar(100),
    ano_vigencia_desde decimal(4),
    ano_vigencia_hasta decimal(4),
    factor_exencion decimal(4,2),
    cod_exencion varchar(5),

    factor_frente_fondo_anterior decimal(5,2),
    factor_superficie_anterior decimal(5,2),
    cod_excepcion_anterior varchar(5),
    factor_excepcion_anterior decimal(4,2),
    factor_altura_anterior decimal(5,2),
    factor_comuna_ah_anterior decimal(5,2),
    factor_guia_terreno_anterior decimal(5,2),
    factor_terreno_anterior decimal(5,2),

    factor_frente_fondo decimal(5,2),
    factor_superficie decimal(5,2),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_altura decimal(5,2),
    factor_comuna_ah decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_terreno decimal(5,2),

    tasa_menor_anterior decimal(5,3),
    tasa_mayor_anterior decimal(5,3),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    avaluo_terreno_anterior decimal(20),
    avaluo_construccion_anterior decimal(20),
    avaluo_total_anterior decimal(20),
    avaluo_exento_anterior decimal(20),
    avaluo_terreno_simulado decimal(20),
    avaluo_construccion_simulado decimal(20),
    avaluo_total_simulado decimal(20),
    avaluo_exento_simulado decimal(20),
    avaluo_terreno decimal(20),
    avaluo_construccion decimal(20),
    avaluo_total decimal(20),
    avaluo_exento decimal(20),
    hay_sobretasa decimal(1),
    cuota_comparacion decimal(20),
    cuota_base decimal(20),
    cuota_sin_benef_alza_gradual decimal(20),
    cont_adicional decimal(20,0),
    cont_sobretasa decimal(20,0),
    cont_concepto_anterior varchar(1),
    cont_cuota1_concepto varchar(1),
    cont_cuota2_concepto varchar(1),
    cont_neta_1 decimal(20,0), -- incluye benef alza gradual
    cont_neta_2 decimal(20,0),
    cont_neta_8 decimal(20,0),
    hay_bam decimal(1,0),
    cuota1 decimal(20),        -- incluye bam
    cuota2 decimal(20),
    cuota8 decimal(20),
    cont_neta_anterior decimal(20,0),
    cont_neta_1_simulado decimal(20,0),
    cont_neta_2_simulado decimal(20,0),
    cuota_anterior decimal(20),
    cuota1_simulado decimal(20),
    cuota2_simulado decimal(20),
    primary key (id_simulacion_avaluo, id_simulacion_contrib, tiempo, rol)
);

create table sal_factor_avaluo_global(
    id_simulacion mediumint not null,
    simulacion varchar(4) not null,
    eac_origen varchar(10) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, eac_origen)
);

create table sal_linea(
    id_simulacion mediumint not null,
    simulacion varchar(4) not null,
    tiempo varchar(10) not null,
    rol varchar(15) not null,
    rol_cnp varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    cod_comuna varchar(5),
    comuna varchar(100),
    cod_direccion_regional varchar(5),
    direccion_regional varchar(100),
    cod_ah varchar(6),
    superficie_maxima_ah decimal(12,2),
    cod_destino_predio varchar(5),
    destino_predio varchar(100),
    cod_destino varchar(5),
    destino varchar(100),
    cod_clase varchar(5),
    clase varchar(100),
    calidad decimal(2,0),
    superficie decimal(11,2),
    numero_piso decimal(3,0),
    frente decimal(8,2),
    fondo decimal(9,0),

    -- factores lineas terreno (anterior)
    factor_frente_fondo_ant decimal(5,2),
    factor_superficie_ant decimal(5,2),
    cod_excepcion_ant varchar(5),
    factor_excepcion_ant decimal(4,2),
    factor_altura_ant decimal(5,2),
    factor_comuna_ah_ant decimal(5,2),
    factor_guia_terreno_ant decimal(5,2),
    factor_terreno_ant decimal(5,2),

    -- factores lineas terreno
    factor_frente_fondo decimal(5,2),
    factor_superficie decimal(5,2),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_altura decimal(5,2),
    factor_comuna_ah decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_terreno decimal(5,2),

    -- factores lineas construccion (anterior)
    factor_depreciacion_ant decimal(6,3),
    factor_guia_comercial_ant decimal(6,2),
    factor_corrector_comercial_ant decimal(6,2),
    factor_comunal_ant decimal(5,2),
    factor_otros_ant decimal(6,2),
    cod_condicion_ant varchar(5),
    factor_condicion_ant decimal(5,2),

    -- factores lineas construccion
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    factor_comunal decimal(5,2),
    factor_otros decimal(6,2),
    cod_condicion varchar(5),
    factor_condicion decimal(5,2),

    valor_unitario decimal(10,2),

    avaluo_anterior decimal(20,0),
    avaluo decimal(20,0),

    primary key (id_simulacion, tiempo, rol, tipo, num_linea)
);

create table sal_predio(
    id_simulacion mediumint not null,
    simulacion varchar(4) not null,
    tiempo varchar(10) not null,
    rol varchar(15) not null,
    rol_cnp varchar(15) not null,
    eac_base varchar(10),
    tipo varchar(5),
    tiene_bien_comun decimal(1),
    cod_comuna varchar(5),
    comuna varchar(100),
    cod_direccion_regional varchar(5),
    direccion_regional varchar(100),
    orden_direccion_regional decimal(2),
    cod_ah varchar(6),
    factor_altura decimal(5,2),
    cod_excepcion varchar(5),
    excepcion varchar(600),
    factor_excepcion decimal(4,2),
    manzana varchar(5),
    num_predio varchar(5),
    cod_destino varchar(5),
    destino varchar(100),
    superficie decimal(10),
    ano_vigencia_desde decimal(4),
    ano_vigencia_hasta decimal(4),
    piso_maximo decimal(3),
    rol_bc varchar(15),
    factor_prorrateo_bc decimal(8,6),
    avaluo_bc decimal(20,0),
    avaluo_bc_prorrateado decimal(20,0),
    -- cod_exencion1,
    -- exencion1,
    -- ano_exencion1,
    -- factor_exencion1,
    -- cod_exencion2,
    -- exencion2,
    -- ano_exencion2,
    -- factor_exencion2,
    -- cod_exencion_particular,
    -- factor_exencion_particular,
    factor_exencion decimal(4,2),
    cod_exencion varchar(5),
    tasa_menor_anterior decimal(5,3),
    tasa_mayor_anterior decimal(5,3),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    avaluo_terreno_anterior decimal(20),
    avaluo_construccion_anterior decimal(20),
    avaluo_total_anterior decimal(20),
    avaluo_exento_anterior decimal(20),
    -- avaluo_afecto_anterior,
    avaluo_afecto_anterior decimal(20),
    afecto_anterior decimal(20),
    -- avaluo_exento_comuna_anterior,
    avaluo_exento_comuna_anterior decimal(20),
    -- avaluo_exento_factor_anterior,
    avaluo_exento_factor_anterior decimal(20),
    -- avaluo_exento_partes_anterior,
    avaluo_exento_partes_anterior decimal(20),
    -- avaluo_exento_habita_anterior,
    avaluo_exento_habita_anterior decimal(20),
    -- avaluo_exento_anterior_ajustado,
    avaluo_exento_anterior_ajustado decimal(20),
    avaluo_terreno decimal(20),
    avaluo_construccion decimal(20),
    avaluo_global decimal(20),
    factor_avaluo_global decimal(5,2),
    avaluo_partes decimal(20),
    avaluo_bienes_comunes decimal(20),
    avaluo_total decimal(20),
    avaluo_exento_comuna decimal(20),
    avaluo_exento_factor decimal(20),
    avaluo_exento_partes decimal(20),
    avaluo_exento_habitacional decimal(20),
    avaluo_exento decimal(20),
    avaluo_afecto decimal(20),
    afecto decimal(1),
    hay_reavaluo decimal(1),
    hay_sobretasa decimal(1),
    cuota_comparacion decimal(20),
    cuota_base decimal(20),
    cuota_sin_benef_alza_gradual decimal(20),
    cuota1 decimal(20),
    cuota2 decimal(20),
    primary key (id_simulacion, tiempo, rol)
);

create table sal_simulacion(
    id_simulacion mediumint not null,
    id_simulacion_avaluo mediumint not null,
    simulacion varchar(4) not null,
    simulacion_avaluo varchar(4) not null,
    activo decimal(1,0),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    factor_ajuste_terreno decimal(5,2),
    factor_ajuste_construccion decimal(5,2),
    exencion_habitacional decimal(20,0),
    monto_cambio_tasa decimal(20,0),
    primary key (id_simulacion)
);

create table sim_contribucion(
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

create table sim_contribuciones2
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    cod_comuna varchar(5) as (substr(rol, 1, 5)),
    num_predio varchar(5) as (substr(rol, 11, 5)),
    cod_comuna_actual varchar(5) not null,
    ano_vigencia_desde decimal(4,0),
    cod_destino varchar(5) not null,

    cnt_pre_avl_total decimal(20,0),     -- avaluo total vigente
    cnt_pre_avl_exento decimal(20,0),    -- avaluo exento vigente
    cnt_pre_avl_afecto decimal(20,0),    -- avaluo afecto vigente
    cnt_pre_avl_exe_ajus decimal(20,0),  -- avaluo exento vigente, ajustado
    cnt_reav_avl_total decimal(20,0),    -- avaluo total simulado
    cnt_reav_avl_exento decimal(20,0),   -- avaluo exento simulado
    cnt_reav_avl_afecto decimal(20,0),   -- avaluo afecto simulado

    cnt_pre_neta decimal(20,0),          -- contribucion neta vigente
    cnt_pre_adic decimal(20,0),          -- contribucion adicional vigente
    cnt_pre_sobretasa decimal(20,0),     -- contribucion sobretasa vigente
    cnt_pre_st_0275 decimal(20,0),       -- recargo 0.025 vigente
    cnt_pre_cuota_compara decimal(20,0), -- cuota comparacion
    cnt_pre_cbase decimal(20,0),         -- cuota base
    cnt_ind_cbase decimal(20,0),         -- indicador cuota base (1=normal, 2=ficticio, 3=BAM)
    cnt_pre_tot_pago decimal(20,0),      -- total a pagar reavaluado
    cnt_pre_concepto varchar(1),         -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)

    hay_sobretasa decimal(1,0),

    cont_sin_benef_alza_gradual decimal(20,0) not null,
    cont_adicional decimal(20,0) not null,

    cont_sobretasa_calc decimal(20,0) as (
        case when hay_sobretasa = 1 then cont_sin_benef_alza_gradual else 0 end),
    cont_sobretasa_ext decimal(20,0),
    cont_sobretasa decimal(20,0) as (coalesce(cont_sobretasa_ext, cont_sobretasa_calc)),

    cont_neta_bam decimal(20,0),
    cont_adicional_bam decimal(20,0),
    cont_sobretasa_bam decimal(20,0),

    cont_neta_1_calc decimal(20,0) as (    
        least(cont_sin_benef_alza_gradual, cnt_pre_cbase * 1.25)),
    cont_neta_1_ext decimal(20,0),
    cont_neta_1 decimal(20,0) as (coalesce(cont_neta_1_ext, cont_neta_1_calc)),

    bam_aplica decimal(1,0) as (
        case 
            when cont_neta_bam is null and cont_adicional_bam is null and cont_sobretasa_bam is null then
                 0
            when cont_neta_1 + cont_adicional + cont_sobretasa <=
                 coalesce(cont_neta_bam, 0) + coalesce(cont_adicional_bam, 0) + coalesce(cont_sobretasa_bam, 0) then
                 0
            else 1 
        end),

    cont_neta_1_final decimal(20,0) as (
        coalesce(cont_neta_1_ext, 
                 case when bam_aplica = 1 then cont_neta_bam else cont_neta_1 end)),

    cont_cuota1_concepto varchar(1), -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)

    cuota1_calc decimal(20,0) as (
        case when cont_neta_bam is null and cont_adicional_bam is null and cont_sobretasa_bam is null then
            cont_neta_1 + cont_adicional + cont_sobretasa
        else
            least(cont_neta_1 + cont_adicional + cont_sobretasa,
                  coalesce(cont_neta_bam, 0) + coalesce(cont_adicional_bam, 0) + coalesce(cont_sobretasa_bam, 0))
        end),
    cuota1_ext decimal(20,0),
    cuota1 decimal(20,0) as (coalesce(cuota1_ext, cuota1_calc)),

    cont_neta_2_calc decimal(20,0) as (
           least(cont_sin_benef_alza_gradual, cont_neta_1 * 1.1)), 
    cont_neta_2_ext decimal(20,0),
    cont_neta_2 decimal(20,0) as (coalesce(cont_neta_2_ext, cont_neta_2_calc)),

    cont_cuota2_concepto varchar(1), -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)
    
    cuota2_calc decimal(20,0) as (cont_neta_2 + cont_sobretasa),
    cuota2_ext decimal(20,0),
    cuota2 decimal(20,0) as (coalesce(cuota2_ext, cuota2_calc)),

    cont_neta_8_calc decimal(20,0) as (
           least(cont_sin_benef_alza_gradual, cont_neta_1 * power(1.1, 7)), 
    cont_neta_8_ext decimal(20,0),
    cont_neta_8 decimal(20,0) as (coalesce(cont_neta_8_ext, cont_neta_8_calc)),
    
    cuota8_calc decimal(20,0) as (cont_neta_8 + cont_sobretasa),
    cuota8_ext decimal(20,0),
    cuota8 decimal(20,0) as (coalesce(cuota8_ext, cuota8_calc)),
    
    es_afecto decimal(1,0) as (case when cuota1 > 0 then 1 else 0 end),
    
    primary key (id_simulacion, rol)
);

create table sim_linea
(
    id_simulacion mediumint not null default -1,
    eac varchar(10) not null,
    rol varchar(15) not null,
    rol_actual varchar(15),
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    cod_comuna varchar(5),
    cod_ah varchar(6),
    superficie_maxima_ah decimal(12,2),
    cod_destino_predio varchar(5),
    cod_destino varchar(5),
    cod_clase_catastro varchar(5),
    calidad_catastro decimal(2,0),
    cod_clase_mapeo varchar(5),
    calidad_mapeo decimal(2,0),
    calidad_particular decimal(2,0),
    cod_clase varchar(5) as (trim(coalesce(cod_clase_mapeo, cod_clase_catastro))), -- trim mientras no reponemos las FK
    calidad decimal(2,0) as (coalesce(calidad_particular, calidad_mapeo, calidad_catastro)),
    superficie decimal(11,2) not null,
    numero_piso decimal(3,0),
    frente decimal(8,2),
    fondo decimal(9,0) as (case when tipo in ('TA', 'TN') and frente > 0 then greatest(superficie / frente, 1) else 0 end),
    fondo_externo decimal(9,0),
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
    factor_excepcion_catastro decimal(4,2),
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
    factor_excepcion decimal(4,2) as (coalesce(factor_excepcion_particular, factor_excepcion_catastro_rev, 1)),
    factor_altura decimal(5,2) not null default 1,
    factor_comuna_ah decimal(5,2) not null default 1,
    factor_guia_terreno decimal(5,2) not null default 1,
    factor_terreno decimal(5,2) as (case when factor_excepcion > 1 
                                         then factor_excepcion * factor_altura 
                                         else least(factor_excepcion, factor_frente_fondo_sup) * factor_altura end),
    factor_terreno_externo decimal(5,2), -- coeficiente_corrector

    -- factores lineas construccion
    factor_depreciacion decimal(6,3) not null default 1,
    factor_guia_comercial decimal(6,2) not null default 1,
    factor_corrector_comercial decimal(6,2) not null default 1,
    factor_comunal decimal(5,2) not null default 1,
    factor_otros decimal(6,2) not null default 1,
    cod_condicion varchar(5),
    factor_condicion decimal(5,2) not null default 1,
    -- valor_unitario_uf decimal(10,2),
    valor_unitario decimal(10,0),
    avaluo_calculado decimal(20,0) as (case when tipo = 'CO' then valor_unitario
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
    avaluo_externo decimal(20,0),
    avaluo decimal(20,0) as (coalesce(avaluo_externo, avaluo_calculado)),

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
    tipo varchar(5) check (tipo is null or tipo in ('BC','PA','PL','RI','RP')) comment 'BC (bien comun), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    tiene_bien_comun decimal(1),
    cod_comuna varchar(5) not null,
    manzana varchar(5) not null,
    num_predio varchar(5) not null,
    rol_actual varchar(15) not null,
    cod_comuna_actual varchar(5) not null,
    manzana_actual varchar(5) not null,
    num_predio_actual varchar(5) not null,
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
    factor_exencion1 decimal(10,6) not null default 0,
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    factor_exencion2 decimal(10,6) not null default 0,
    cod_exencion_particular varchar(5), -- se obtiene de exencion_predio
    factor_exencion_particular decimal(10,6), -- se obtiene de exencion_predio
    factor_exencion decimal(10,6) as (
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
    avaluo_total_anterior decimal(20,0) not null,
    avaluo_exento_anterior decimal(20,0) not null,  -- TODO: esto debe pasar a ser el coalesce(externo, calculado)!
    avaluo_exento_anterior_externo decimal(20,0),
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
    avaluo_total_externo decimal(20,0),
    avaluo_total decimal(20,0) as (
        coalesce(
          avaluo_total_externo,
          avaluo_lineas_terreno 
        + avaluo_lineas_construccion
        + avaluo_global * factor_avaluo_global
        + avaluo_partes
        + avaluo_bienes_comunes)),
    avaluo_exento_comuna decimal(20,0) not null default 0,
    avaluo_exento_factor decimal(20,0) as (
        case when tipo != 'BC' then coalesce(factor_exencion * avaluo_total, 0)
             else 0
        end),
    avaluo_exento_partes decimal(20,0) not null default 0,
    avaluo_exento_habitacional decimal(20,0) not null default 0,
    avaluo_exento_total decimal(20,0) not null default 0,
    avaluo_exento_externo decimal(20,0),
    avaluo_exento decimal(20,0) as (
        coalesce(avaluo_exento_externo,
                 greatest(avaluo_exento_comuna,
                          avaluo_exento_factor,
                          avaluo_exento_partes,
                          avaluo_exento_habitacional,
                          avaluo_exento_total))),
    avaluo_afecto decimal(20,0) as (avaluo_total - avaluo_exento),
    afecto decimal(1,0) as (case when avaluo_afecto > 0 then 1 else 0 end),

    avaluo_total_anterior_brmaecontot decimal(20,0),
    avaluo_exento_anterior_brmaecontot decimal(20,0),
    avaluo_total_brmaecontot decimal(20,0),
    avaluo_exento_brmaecontot decimal(20,0),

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
