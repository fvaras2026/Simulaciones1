use avaluo20;

-- drop tables

drop table if exists bien_comun cascade;
drop table if exists contribucion cascade;
drop table if exists linea cascade;
drop table if exists predio cascade;
drop table if exists prueba cascade;

-- create tables

create table bien_comun
(
    id_proceso mediumint not null default -1,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (id_proceso, rol_predio, rol_bien_comun)
);

alter table bien_comun add index idx_biencm_predio(id_proceso, rol_predio);

create table contribucion
(
    id_proceso mediumint not null default -1,
    eac_base varchar(10),
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    ano_eac decimal(4,0),
    cod_destino varchar(5),

    avaluo_total_anterior_mbase decimal(20,0),
    avaluo_exento_anterior_mbase decimal(20,0),
    avaluo_afecto_anterior_mbase decimal(20,0),
    
    avaluo_exento_anterior_ajustado decimal(20,0), -- no se que sentido tiene, pero mantenemos dato de proceso antiguo

    cuota_sin_alza_gradual_anterior_mbase decimal(20,0),
    cuota_neta_anterior_mbase decimal(20,0),
    cuota_sobretasa_anterior_mbase decimal(20,0),
    cuota_adicional_anterior_mbase decimal(20,0),
    cuota_comparacion_anterior_mbase decimal(20,0),
    cuota_base_anterior_mbase decimal(20,0),
    cuota_base_anterior_ind varchar(1),  -- indicador cuota base (1=normal, 2=ficticio, 3=BAM)
    cuota_anterior_mbase decimal(20,0),  -- total a pagar
    concepto_giro_anterior varchar(1),   -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)

    actualizacion_anterior_destino decimal(7,6) not null default 1,
    actualizacion_destino_contrib decimal(7,6) not null default 1,

    avaluo_total_mbase decimal(20,0),
    avaluo_exento_mbase decimal(20,0),
    avaluo_afecto_mbase decimal(20,0),

    piso_avaluo_tasa1_mbase decimal(20,0),
    tasa1 decimal(5,3),
    piso_avaluo_tasa2_mbase decimal(20,0),
    tasa2 decimal(5,3),
    cuota_base_minima_mbase decimal(20,0),

    tiene_sobretasa decimal(1,0),

    cuota_comparacion_ext decimal(20,0),
    cuota_sin_alza_gradual_ext decimal(20,0),
    cuota_sobretasa_ext decimal(20,0),
    cuota_adicional_ext decimal(20,0), -- sobretasa adicional, 0.025%
    cuota_neta1_ext decimal(20,0),
    cuota_neta2_ext decimal(20,0),
    cuota1_concepto_ext varchar(1), -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)
    cuota2_concepto_ext varchar(1), -- concepto giro (1=sin beneficio, 2=alza gradual, 3=BAM)
    cuota1_ext decimal(20,0),
    cuota2_ext decimal(20,0),

    cuota_neta_bam_mbase decimal(20,0),
    cuota_adicional_bam_mbase decimal(20,0),
    cuota_sobretasa_bam_mbase decimal(20,0),

    afecto int,
    exento int,

    primary key (id_proceso, rol)
);

alter table contribucion add index idx_contrib_cmn(id_proceso, cod_comuna);
alter table contribucion add index idx_contrib_cmncnp(id_proceso, cod_comuna_cnp);

-- contribucion, eliminacion columnas calculadas
alter table contribucion
    drop column cod_comuna_cnp,
    drop column manzana_cnp,
    drop column num_predio_cnp,
    drop column rol_actual,
    drop column es_futuro,
    drop column piso_avaluo_tasa1,
    drop column piso_avaluo_tasa2,
    drop column cuota_base_minima,
    drop column avaluo_total_anterior,
    drop column avaluo_exento_anterior,
    drop column cuota_sin_alza_gradual_anterior,
    drop column avaluo_total,
    drop column avaluo_exento,
    drop column cuota_anterior,
    drop column es_afecto_anterior,
    drop column cuota_neta_bam,
    drop column cuota_sobretasa_bam,
    drop column cuota_adicional_bam,
    drop column cuota_comparacion_calc,
    drop column cuota_comparacion,
    drop column cuota_base,
    drop column cuota_sin_alza_gradual_parte1,
    drop column cuota_sin_alza_gradual_parte2,
    drop column cuota_sin_alza_gradual_anual_base,
    drop column cuota_sin_alza_gradual_anual,
    drop column cuota_sin_alza_gradual_calc,
    drop column cuota_sin_alza_gradual,
    drop column cuota_adicional_anual_base,
    drop column cuota_adicional_anual,
    drop column cuota_adicional_calc,
    drop column cuota_adicional_calc_par,
    drop column cuota_sobretasa_calc,
    drop column cuota_sobretasa_calc_par,
    drop column alza_gradual1_aplica,
    drop column cuota_neta1_calc,
    drop column cuota_neta1_calc_par,
    drop column bam_aplica,
    drop column cuota_neta1,
    drop column cuota_adicional1,
    drop column cuota_sobretasa1,
    drop column cuota1_calc,
    drop column cuota1,
    drop column cuota1_sin_alza_gradual,
    drop column es_afecto,
    drop column cuota1_concepto_calc,
    drop column cuota1_concepto,
    drop column alza_gradual2_aplica,
    drop column cuota_neta2_calc,
    drop column cuota_neta2_calc_par,
    drop column cuota_neta2,
    drop column cuota_adicional2,
    drop column cuota_sobretasa2,
    drop column cuota2_calc,
    drop column cuota2,
    drop column cuota2_sin_alza_gradual,
    drop column cuota2_concepto_calc,
    drop column cuota2_concepto;

-- contribucion, columnas calculadas
alter table contribucion
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add rol_actual varchar(15) as (concat(cod_comuna, manzana, num_predio)),

    add es_futuro decimal(1,0) as (case when ano_eac <= ano_vigencia_desde then 1 else 0 end),
    
    -- columnas calculadas: montos actualizados

    add piso_avaluo_tasa1 decimal(20,0) as (
        actualizacion_destino_contrib * piso_avaluo_tasa1_mbase),
    add piso_avaluo_tasa2 decimal(20,0) as (
        actualizacion_destino_contrib * piso_avaluo_tasa2_mbase),
    add cuota_base_minima decimal(20,0) as (
        actualizacion_destino_contrib * cuota_base_minima_mbase),

    -- avaluo_total_anterior decimal(20,0) as (
    --     actualizacion_destino_contrib * round(actualizacion_anterior_destino * avaluo_total_anterior_mbase)),
    add avaluo_total_anterior decimal(20,0) as (avaluo_total_anterior_mbase),
    -- avaluo_exento_anterior decimal(20,0) as (
    --     actualizacion_destino_contrib * round(actualizacion_anterior_destino * avaluo_exento_anterior_mbase)),
    add avaluo_exento_anterior decimal(20,0) as (avaluo_exento_anterior_mbase),
    -- cuota_sin_alza_gradual_anterior decimal(20,0) as (
    --     actualizacion_destino_contrib * round(actualizacion_anterior_destino * cuota_sin_alza_gradual_anterior_mbase)),
    add cuota_sin_alza_gradual_anterior decimal(20,0) as (cuota_sin_alza_gradual_anterior_mbase),
    -- avaluo_total decimal(20,0) as (
    --     actualizacion_destino_contrib * avaluo_total_mbase),
    add avaluo_total decimal(20,0) as (avaluo_total_mbase),
    -- avaluo_exento decimal(20,0) as (
    --     actualizacion_destino_contrib * avaluo_exento_mbase),
    add avaluo_exento decimal(20,0) as (avaluo_exento_mbase),
    -- cuota_anterior decimal(20,0) as (
    --     actualizacion_destino_contrib * round(actualizacion_anterior_destino * cuota_anterior_mbase)),
    add cuota_anterior decimal(20,0) as (cuota_anterior_mbase),
    add es_afecto_anterior decimal(1,0) as (
        case when cuota_anterior > 0 then 1 else 0 end),

    add cuota_neta_bam decimal(20,0) as (
        actualizacion_destino_contrib * cuota_neta_bam_mbase),
    add cuota_sobretasa_bam decimal(20,0) as (
        actualizacion_destino_contrib * cuota_sobretasa_bam_mbase),
    add cuota_adicional_bam decimal(20,0) as (
        actualizacion_destino_contrib * cuota_adicional_bam_mbase),

    -- columnas calculadas: proceso

    add cuota_comparacion_calc decimal(20,0) as (
        cuota_sin_alza_gradual_anterior),

    add cuota_comparacion decimal(20,0) as (
        coalesce(cuota_comparacion_ext, cuota_comparacion_calc)),
    
    add cuota_base decimal(20,0) as (
        -- case when es_futuro = 0 then greatest(cuota_comparacion, cuota_base_minima) else 0 end),
        greatest(cuota_comparacion, cuota_base_minima)),

    add cuota_sin_alza_gradual_parte1 decimal(20,0) as (
        -- si piso_avaluo_tasa2 is null -> parte1 = max(0, avaluo_total - max(avaluo_exento, piso_avaluo_tasa1))
        greatest(0,
                 least(avaluo_total, coalesce(piso_avaluo_tasa2, avaluo_total))
                 - greatest(avaluo_exento, coalesce(piso_avaluo_tasa1, 0)))),

    add cuota_sin_alza_gradual_parte2 decimal(20,0) as (
        -- si piso_avaluo_tasa2 is null -> parte2 = max(0, avaluo_total - avaluo_total) = 0
        greatest(0,
                 avaluo_total
                 - greatest(avaluo_exento, coalesce(piso_avaluo_tasa2, avaluo_total)))),

    add cuota_sin_alza_gradual_anual_base decimal(20,0) as (
        0.01 -- 0.01 porque las tasas son porcentuales
        * (coalesce(tasa1 * cuota_sin_alza_gradual_parte1, 0) + 
           coalesce(tasa2 * cuota_sin_alza_gradual_parte2, 0))),

    add cuota_sin_alza_gradual_anual decimal(20,0) as (
        cuota_sin_alza_gradual_anual_base + mod(cuota_sin_alza_gradual_anual_base, 2)),

    add cuota_sin_alza_gradual_calc decimal(20,0) as (
        0.5 * cuota_sin_alza_gradual_anual), -- 0.5 para llevar el dato a semestre

    add cuota_sin_alza_gradual decimal(20,0) as (
        coalesce(cuota_sin_alza_gradual_ext, cuota_sin_alza_gradual_calc)),

    add cuota_adicional_anual_base decimal(20,0) as (
          0.00025            -- factor contribucion adicional
        * greatest(0, avaluo_total - greatest(avaluo_exento, coalesce(piso_avaluo_tasa2, 0)))),

    add cuota_adicional_anual decimal(20,0) as (
        cuota_adicional_anual_base + mod(cuota_adicional_anual_base, 2)),

    add cuota_adicional_calc decimal(20,0) as (
        0.5 * cuota_adicional_anual), -- 0.5 para llevar el dato a semestre

    add cuota_adicional_calc_par decimal(20,0) as (    
        cuota_adicional_calc + mod(cuota_adicional_calc, 2)),

    add cuota_sobretasa_calc decimal(20,0) as (
        case when tiene_sobretasa = 1 then cuota_sin_alza_gradual else 0 end),

    add cuota_sobretasa_calc_par decimal(20,0) as (    
        cuota_sobretasa_calc + mod(cuota_sobretasa_calc, 2)),

    add alza_gradual1_aplica decimal(1,0) as (
        case
            when es_futuro = 1 then 0
            when coalesce(cuota_sin_alza_gradual, 0) <= coalesce(cuota_base, 0) * 1.25 then 0 
            else 1
        end),

    add cuota_neta1_calc decimal(20,0) as (
        case when alza_gradual1_aplica = 1 then coalesce(cuota_base, 0) * 1.25
             else coalesce(cuota_sin_alza_gradual, 0)
        end),
    
    add cuota_neta1_calc_par decimal(20,0) as (    
        cuota_neta1_calc + mod(cuota_neta1_calc, 2)),

    add bam_aplica decimal(1,0) as (
        case 
            when cuota_neta_bam is null and cuota_adicional_bam is null and cuota_sobretasa_bam is null 
                then 0
            when cuota_neta1_calc_par + cuota_adicional_calc_par + cuota_sobretasa_calc_par <=
                 coalesce(cuota_neta_bam, 0) + coalesce(cuota_adicional_bam, 0) + coalesce(cuota_sobretasa_bam, 0) 
                then 0
                else 1 
        end),

    add cuota_neta1 decimal(20,0) as (
        coalesce(cuota_neta1_ext, 
                 case when bam_aplica = 1 then cuota_neta_bam else cuota_neta1_calc_par end,
                 0)),

    add cuota_adicional1 decimal(20,0) as (
        coalesce(cuota_adicional_ext, 
                 case when bam_aplica = 1 then cuota_adicional_bam else cuota_adicional_calc_par end,
                 0)),

    add cuota_sobretasa1 decimal(20,0) as (
        coalesce(cuota_sobretasa_ext, 
                 case when bam_aplica = 1 then cuota_sobretasa_bam else cuota_sobretasa_calc_par end,
                 0)),

    add cuota1_calc decimal(20,0) as (
        cuota_neta1 + cuota_adicional1 + cuota_sobretasa1),

    add cuota1 decimal(20,0) as (
        coalesce(cuota1_ext, cuota1_calc)),

    add cuota1_sin_alza_gradual decimal(20,0) as (
        cuota_sin_alza_gradual + cuota_adicional1 + cuota_sobretasa1),

    add es_afecto decimal(1,0) as (
        case when cuota1 > 0 then 1 else 0 end),

    add cuota1_concepto_calc varchar(1) as (
        case when bam_aplica = 1 then '4'
             when cuota1 = 0 then '0'
             when es_futuro = 1 then '1'
             when alza_gradual1_aplica = 1 then '2'
             else '1'
        end),

    add cuota1_concepto varchar(1) as (
        coalesce(cuota1_concepto_ext, cuota1_concepto_calc)),
        
    add alza_gradual2_aplica decimal(1,0) as (
        case
            when es_futuro = 1 then 0
            when coalesce(cuota_sin_alza_gradual, 0) <= coalesce(cuota_neta1_ext, cuota_neta1_calc_par) * 1.1 then 0 
            else 1
        end),
    
    add cuota_neta2_calc decimal(20,0) as (
        case when alza_gradual2_aplica = 1 then coalesce(cuota_neta1_ext, cuota_neta1_calc_par) * 1.1
             else coalesce(cuota_sin_alza_gradual, 0)
        end),

    add cuota_neta2_calc_par decimal(20,0) as (    
        cuota_neta2_calc + mod(cuota_neta2_calc, 2)),

    add cuota_neta2 decimal(20,0) as (
        coalesce(cuota_neta2_ext, cuota_neta2_calc_par, 0)),

    add cuota_adicional2 decimal(20,0) as (
        coalesce(cuota_adicional_ext, cuota_adicional_calc_par, 0)),

    add cuota_sobretasa2 decimal(20,0) as (
        coalesce(cuota_sobretasa_ext, cuota_sobretasa_calc_par, 0)),

    add cuota2_calc decimal(20,0) as (
        cuota_neta2 + cuota_adicional2 + cuota_sobretasa2),

    add cuota2 decimal(20,0) as (
        coalesce(cuota2_ext, cuota2_calc)),

    add cuota2_sin_alza_gradual decimal(20,0) as (
        cuota_sin_alza_gradual + cuota_adicional2 + cuota_sobretasa2),

    add cuota2_concepto_calc varchar(1) as (
        case when cuota2 = 0 then '0'
             when es_futuro = 1 then '1'
             when bam_aplica = 1 then '4'
             when alza_gradual2_aplica = 1 then '2'
             else '1'
        end),

    add cuota2_concepto varchar(1) as (
        coalesce(cuota2_concepto_ext, cuota2_concepto_calc))
    ;

create table linea
(
    id_proceso mediumint not null default -1,
    eac_base varchar(10) not null,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    rol_actual varchar(15) as (concat(cod_comuna, manzana, num_predio)),
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    cod_ah varchar(6),
    cod_destino_predio varchar(5),
    cod_destino varchar(5),
    
    cod_clase_catastro varchar(5),
    cod_clase_mapeo varchar(5),
    cod_clase varchar(5) as (trim(coalesce(cod_clase_mapeo, cod_clase_catastro))), -- trim mientras no reponemos las FK

    calidad_catastro decimal(2,0),
    calidad_mapeo decimal(2,0),
    calidad_ext decimal(2,0),
    calidad decimal(2,0) as (coalesce(calidad_ext, calidad_mapeo, calidad_catastro)),

    superficie decimal(11,2),
    numero_piso decimal(3,0),
    frente decimal(8,2),
    
    fondo_calc decimal(9,0) as (case when frente is null then null
                                     when tipo in ('TA', 'TN') and frente > 0 then greatest(superficie / frente, 1) 
                                     else 0 
                                end),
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
    factor_frente_fondo_calc decimal(5,2),
    factor_frente_fondo_ext decimal(5,2),
    factor_frente_fondo decimal(5,2) as (coalesce(factor_frente_fondo_ext, factor_frente_fondo_calc, 1)),

    factor_superficie_calc decimal(5,2),
    factor_superficie_ext decimal(5,2),
    factor_superficie decimal(5,2) as (coalesce(factor_superficie_ext, factor_superficie_calc, 1)),

    factor_frente_fondo_sup decimal(5,2) as (factor_frente_fondo * factor_superficie),

    cod_excepcion_catastro varchar(5),
    /*
    cod_excepcion_catastro_rev varchar(5) as (
        case when cod_excepcion_catastro in ('19','20','25','26','27','28','29','30','31','32','33','34','35','36','37','38',
                                             '55','56','57','58','59','60','61','62','63','66','67','68','69','70','74',
                                             '81','82','83','84','91','92')
             then '99' else cod_excepcion_catastro end),
    */
    cod_excepcion_ext varchar(5),
    -- cod_excepcion varchar(5) as (coalesce(cod_excepcion_ext, cod_excepcion_catastro_rev)),
    cod_excepcion varchar(5) as (coalesce(cod_excepcion_ext, cod_excepcion_catastro)),

    factor_excepcion_catastro decimal(4,2),
    
    -- TODO: eliminar esta columna (ojo que hay un uso)
    factor_excepcion_catastro_rev decimal(4,2) as (
        case when cod_excepcion_catastro in ('19','20','25','26','27','28','29','30','31','32','33','34','35','36','37','38',
                                             '55','56','57','58','59','60','61','62','63','66','67','68','69','70','74',
                                             '81','82','83','84','91','92')
             then 1 else factor_excepcion_catastro end),

    factor_excepcion_ext decimal(4,2),
    -- factor_excepcion decimal(4,2) as (coalesce(factor_excepcion_ext, factor_excepcion_catastro_rev, 1)),
    factor_excepcion decimal(4,2) as (coalesce(factor_excepcion_ext, factor_excepcion_catastro, 1)),

    factor_altura_calc decimal(5,2),
    factor_altura_ext decimal(5,2),
    factor_altura decimal(5,2) as (coalesce(factor_altura_ext, factor_altura_calc, 1)),
    
    factor_comuna_ah_calc decimal(5,2),
    factor_comuna_ah_ext decimal(5,2),
    factor_comuna_ah decimal(5,2) as (coalesce(factor_comuna_ah_ext, factor_comuna_ah_calc, 1)),

    factor_guia_terreno_calc decimal(5,2),
    factor_guia_terreno_ext decimal(5,2),
    factor_guia_terreno decimal(5,2) as (coalesce(factor_guia_terreno_ext, factor_guia_terreno_calc, 1)),

    usa_factor_excepcion decimal(1,0) as 
        (case when tipo_terreno = 0 then 0
              when factor_excepcion > 1 then 1
              when factor_excepcion = 1 then 0
              when factor_excepcion < factor_frente_fondo_sup then 1
              else 0
         end),

    usa_factor_frente_fondo decimal(1,0) as 
        (case when tipo_terreno = 0 then 0
              when factor_excepcion > 1 then 0
              when factor_excepcion < factor_frente_fondo_sup then 0
              when factor_frente_fondo = 1 then 0
              else 1
         end),

    usa_factor_superficie decimal(1,0) as 
        (case when tipo_terreno = 0 then 0
              when factor_excepcion > 1 then 0
              when factor_excepcion < factor_frente_fondo_sup then 0
              when factor_superficie = 1 then 0
              else 1
         end),

    factor_terreno_utilizado varchar(3) as
        (case when tipo_terreno = 0 then null
              when coalesce(factor_excepcion, 1) = 1 
                   and coalesce(factor_frente_fondo, 1) = 1
                   and coalesce(factor_superficie, 1) = 1
                   then null
              when factor_excepcion = factor_frente_fondo_sup then 'dos'
              when factor_excepcion > 1 then 'exc'
              when factor_excepcion = 1 then 'ffs'
              when factor_excepcion < factor_frente_fondo_sup then 'exc'
              else 'ffs'
         end),

    -- coeficiente_corrector
    factor_corrector_terreno_calc decimal(5,2) as (case when factor_excepcion > 1 
                                                        then factor_excepcion * factor_altura 
                                                        else least(factor_excepcion, factor_frente_fondo_sup) * factor_altura end),
    factor_corrector_terreno_ext decimal(5,2),
    factor_corrector_terreno decimal(5,2) as (coalesce(factor_corrector_terreno_ext, factor_corrector_terreno_calc)),

    -- factores lineas construccion
    factor_depreciacion_calc decimal(6,3),
    factor_depreciacion_ext decimal(6,3),
    factor_depreciacion decimal(6,3) as (coalesce(factor_depreciacion_ext, factor_depreciacion_calc, 1)),

    factor_guia_comercial_calc decimal(6,2),
    factor_guia_comercial_ext decimal(6,2),
    factor_guia_comercial decimal(6,2) as (coalesce(factor_guia_comercial_ext, factor_guia_comercial_calc, 1)),

    factor_corrector_comercial_calc decimal(6,2),
    factor_corrector_comercial_ext decimal(6,2),
    factor_corrector_comercial decimal(6,2) as (coalesce(factor_corrector_comercial_ext, factor_corrector_comercial_calc, 1)),

    factor_comunal_calc decimal(5,2),
    factor_comunal_ext decimal(5,2),
    factor_comunal decimal(5,2) as (coalesce(factor_comunal_ext, factor_comunal_calc, 1)),
    
    factor_otros_calc decimal(6,2),
    factor_otros_ext decimal(6,2),
    factor_otros decimal(6,2) as (coalesce(factor_otros_ext, factor_otros_calc, 1)),

    cod_condicion varchar(5),
    factor_condicion_calc decimal(5,2),
    factor_condicion_ext decimal(5,2),
    factor_condicion decimal(5,2) as (coalesce(factor_condicion_ext, factor_condicion_calc, 1)),
    
    valor_unitario decimal(10,0),
    
    avaluo_calc decimal(20,0) as (case when tipo = 'CO' then truncate(
                                                                 valor_unitario
                                                               * superficie
                                                               * coalesce(factor_depreciacion, 1)
                                                               * coalesce(factor_guia_comercial, 1)
                                                               * coalesce(factor_corrector_comercial, 1)
                                                               * coalesce(factor_comunal, 1)
                                                               * coalesce(factor_condicion, 1)
                                                               * coalesce(factor_otros, 1),
                                                             0)
                                                        else valor_unitario 
                                                           * superficie 
                                                           * coalesce(factor_guia_terreno, 1)
                                                           * coalesce(factor_corrector_terreno, 1)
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
    
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table linea add index idx_linea_cmn(id_proceso, cod_comuna);
alter table linea add index idx_linea_cmncnp(id_proceso, cod_comuna_cnp);

create table predio
(
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    num_lineas_terreno int,
    num_lineas_construccion int,
    rol_padre varchar(15),
    num_partes int,
    direccion varchar(100),
    propietario varchar(100),
    direccion_postal varchar(100),
    cod_comuna_postal varchar(5),
    cod_postal varchar(5),
    rut_propietario varchar(20),
    tipo_camino varchar(25),
    distancia_camino mediumint,
    eac_base varchar(10),
    tipo varchar(5) check (tipo is null or tipo in ('BC','CO','PA','PL','RI','RP')) comment 'BC (bien comun), CO (copropiedad: asociado a bienes comunes), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    superficie decimal(10,0) not null,
    superficie_terreno decimal(10,0), -- suma de superficie de lineas de terreno, deberia coincidir con superficie
    superficie_construccion decimal(10,0), -- suma de superficie de lineas de construccion
    volumen_construccion decimal(10,0), -- suma de volumen de lineas de construccion
    superficie_partes decimal(11,2),
    ano_vigencia_desde decimal(4,0) /* not null */,
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    factor_exencion1 decimal(10,6) not null default 0,
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    factor_exencion2 decimal(10,6) not null default 0,
    cod_exencion_ext varchar(5), -- se obtiene de exencion_predio
    factor_exencion_ext decimal(10,6), -- se obtiene de exencion_predio
    otro varchar(4),
    
    exencion_habitacional decimal(20,0),

    tasa_menor_anterior decimal(5,3),
    tasa_mayor_anterior decimal(5,3),
    tasa_menor decimal(5,3) not null,
    tasa_mayor decimal(5,3) not null,
    
    -- datos de linea de terreno
    cod_ah_anterior varchar(6), -- ah de linea de terreno, de parte, o de bien comun
    cod_ah varchar(6), -- ah de linea de terreno, de parte, o de bien comun
    factor_altura decimal(5,2),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_frente_fondo decimal(5,2),
    factor_superficie decimal(5,2),
    factor_comuna_ah decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_terreno_utilizado varchar(3),
    valor_unitario_terreno decimal(10,0),

    -- datos bien comun 1
    rol_bc_1 varchar(15),
    factor_prorrateo_bc_1 decimal(8,6),
    avaluo_bc_1 decimal(20,0),
    avaluo_bc_prorrateado_1 decimal(20,0),
    unidades_bc_1 int,

    -- datos bien comun 2
    rol_bc_2 varchar(15),
    factor_prorrateo_bc_2 decimal(8,6),
    avaluo_bc_2 decimal(20,0),
    avaluo_bc_prorrateado_2 decimal(20,0),
    unidades_bc_2 int,
    
    avaluo_terreno_anterior decimal(20,0),
    avaluo_construccion_anterior decimal(20,0),

    avaluo_total_anterior_hist decimal(20,0),
    avaluo_total_anterior_ext decimal(20,0),
    avaluo_total_anterior_ajustado decimal(20,0),

    avaluo_exento_anterior_hist decimal(20,0),
    avaluo_exento_comuna_anterior decimal(20,0) not null default 0,
    avaluo_exento_partes_anterior decimal(20,0) not null default 0,
    avaluo_exento_anterior_ext decimal(20,0),
    avaluo_exento_anterior_ajustado decimal(20,0),

    -- factor de actualizacion para ajustar valores anteriores 
    factor_actualizacion decimal(7,6),

    avaluo_terreno decimal(20,0) not null default 0,
    avaluo_terreno_partes decimal(20,0),
    avaluo_construccion decimal(20,0) not null default 0,
    avaluo_construccion_partes decimal(20,0),
    avaluo_global decimal(20,0) not null default 0,
    factor_avaluo_global decimal(9,6) not null default 1,
    avaluo_partes decimal(20,0) not null default 0,
    avaluo_bienes_comunes decimal(20,0) not null default 0,
    avaluo_total_ext decimal(20,0),
    avaluo_exento_comuna decimal(20,0) not null default 0,
    avaluo_exento_partes decimal(20,0) not null default 0,
    avaluo_exento_total decimal(20,0) not null default 0,
    avaluo_exento_ext decimal(20,0),

    tipo_sne varchar(5),
    
    hay_reavaluo decimal(1,0),
    anulacion_sobretasa varchar(5),
    tipo_abandono varchar(5),
    inicio_sobretasa decimal(5,0),
    fin_periodo decimal(5,0),
    hay_sobretasa decimal(1,0),
    cuota_comparacion decimal(20,0),
    cuota_base decimal(20,0),
    cuota_sin_benef_alza_gradual decimal(20,0),

    primary key (id_proceso, rol)
);

alter table predio
    drop column cod_comuna_cnp,
    drop column manzana_cnp,
    drop column num_predio_cnp,
    drop column rol_actual,
    drop column rut_propietario_num,
    drop column rut_propietario_dv,
    drop column superficie_agregada,
    drop column factor_exencion,
    drop column cod_exencion,
    drop column ano_exencion,
    drop column avaluo_total_anterior,
    drop column avaluo_exento_factor_anterior,
    drop column avaluo_exento_habita_anterior,
    drop column avaluo_exento_anterior_calc,
    drop column avaluo_exento_anterior,
    drop column tipo_avaluo_exento_anterior,
    drop column avaluo_total_calc,
    drop column avaluo_total,
    drop column avaluo_exento_factor,
    drop column avaluo_exento_habitacional,
    drop column avaluo_exento_calc,
    drop column avaluo_exento,
    drop column tipo_avaluo_exento,
    drop column avaluo_afecto,
    drop column afecto,
    drop column es_sne
;

alter table predio
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add rol_actual varchar(15) as (concat(cod_comuna, manzana, num_predio)),
    add rut_propietario_num varchar(20) as (left(rut_propietario, length(rut_propietario) - 2)),
    add rut_propietario_dv varchar(1) as (case when trim(rut_propietario) = '-' then ' ' else right(rut_propietario, 1) end),
    add superficie_agregada decimal(11,2) as (coalesce(superficie_partes, superficie_terreno, superficie)),
    add factor_exencion decimal(10,6) as (
        greatest(factor_exencion1, factor_exencion2, coalesce(factor_exencion_ext, 0))),
    add cod_exencion varchar(5) as (
        case factor_exencion
             when 0 then null
             when factor_exencion1 then cod_exencion1
             when factor_exencion2 then cod_exencion2
             when factor_exencion_ext then cod_exencion_ext
             else null
        end),
    add ano_exencion decimal(4,0) as (
        case factor_exencion
             when 0 then null
             when factor_exencion1 then ano_exencion1
             when factor_exencion2 then ano_exencion2
             when factor_exencion_ext then null
             else null
        end),
    add avaluo_total_anterior decimal(20,0) as (coalesce(avaluo_total_anterior_ext, 
                                                     avaluo_total_anterior_hist)),
    add avaluo_exento_factor_anterior decimal(20,0) as (
        case when tipo != 'BC' then coalesce(factor_exencion * avaluo_total_anterior, 0)
             else 0
        end),
    add avaluo_exento_habita_anterior decimal(20,0) as (
        case when tipo not in ('BC', 'PA') and cod_destino = 'H'
            then coalesce(least(exencion_habitacional, avaluo_total_anterior), 0)
            else 0
        end),
    add avaluo_exento_anterior_calc decimal(20,0) as (
        greatest(avaluo_exento_comuna_anterior,
                 avaluo_exento_factor_anterior,
                 avaluo_exento_partes_anterior,
                 avaluo_exento_habita_anterior)),
    add avaluo_exento_anterior decimal(20,0) as (coalesce(avaluo_exento_anterior_ext, 
                                                      avaluo_exento_anterior_calc,
                                                      avaluo_exento_anterior_hist)),
    add tipo_avaluo_exento_anterior varchar(5) as (
        case when coalesce(avaluo_exento_anterior_calc, 0) = 0 then ''
             when avaluo_exento_anterior_calc = avaluo_exento_comuna_anterior then 'CMUNA'
             when avaluo_exento_anterior_calc = avaluo_exento_factor_anterior then 'FCTOR'
             when avaluo_exento_anterior_calc = avaluo_exento_habita_anterior then 'HBTCN'
             when avaluo_exento_anterior_calc = avaluo_exento_partes_anterior then 'PARTE'
             else 'OTRO' end),
    add avaluo_total_calc decimal(20,0) as (
          avaluo_terreno 
        + avaluo_construccion
        + avaluo_global * factor_avaluo_global
        + avaluo_partes
        + avaluo_bienes_comunes),
    add avaluo_total decimal(20,0) as (coalesce(avaluo_total_ext, avaluo_total_calc)),
    add avaluo_exento_factor decimal(20,0) as (
        case when tipo != 'BC' then coalesce(factor_exencion * avaluo_total, 0)
             else 0
        end),
    add avaluo_exento_habitacional decimal(20,0) as (
        case when tipo not in ('BC', 'PA')
              and (cod_destino = 'H' or
                   (otro like '%H%' and avaluo_total <= exencion_habitacional))
            then coalesce(least(exencion_habitacional, avaluo_total), 0)
            else 0
        end),
    add avaluo_exento_calc decimal(20,0) as (
        greatest(avaluo_exento_comuna,
                 avaluo_exento_factor,
                 avaluo_exento_partes,
                 avaluo_exento_habitacional,
                 avaluo_exento_total)),
    add avaluo_exento decimal(20,0) as (coalesce(avaluo_exento_ext, avaluo_exento_calc)),
    add tipo_avaluo_exento varchar(5) as (
        case when coalesce(avaluo_exento_calc, 0) = 0 then ''
             when avaluo_exento_calc = avaluo_exento_comuna then 'CMUNA'
             when avaluo_exento_calc = avaluo_exento_factor and factor_exencion = factor_exencion1 then 'FCTR1'
             when avaluo_exento_calc = avaluo_exento_factor and factor_exencion = factor_exencion2 then 'FCTR2'
             when avaluo_exento_calc = avaluo_exento_habitacional then 'HBTCN'
             when avaluo_exento_calc = avaluo_exento_partes then 'PARTE'
             when avaluo_exento_calc = avaluo_exento_total then 'TOTAL'
             else 'OTRO' end),

    add avaluo_afecto decimal(20,0) as (avaluo_total - avaluo_exento),
    add afecto decimal(1,0) as (case when avaluo_afecto > 0 then 1 else 0 end),
    add es_sne decimal(1,0) as (case when tipo_sne in ('PA', 'PL', 'SNE') then 1 else 0 end)
;

alter table predio add index idx_predio_cmn(id_proceso, cod_comuna);
alter table predio add index idx_predio_mnz(id_proceso, cod_comuna, manzana);
alter table predio add index idx_predio_padre(id_proceso, rol_padre);
alter table predio add index idx_predio_rolact(id_proceso, rol_actual);
alter table predio add index idx_predio_cmncnp(id_proceso, cod_comuna_cnp);
alter table predio add index idx_predio_tipcmn(id_proceso, tipo, cod_comuna_cnp);
alter table predio add index idx_predio_ah(id_proceso, cod_ah);
-- tal vez se pueda eliminar idx_predio_cmncnp, no me queda claro que se este usando

-- predios a considerar en la prueba
create table prueba 
(
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    nombre varchar(50) not null,
    descripcion varchar(100),
    primary key (id_proceso, rol, nombre)
);

-- create foreign keys

/*
alter table bien_comun 
 add constraint fk_bcomun_biencomun
    foreign key (id_proceso, rol_bien_comun) 
    references predio (id_proceso, rol) 
    on delete cascade on update no action;

alter table bien_comun 
 add constraint fk_bcomun_predio
    foreign key (id_proceso, rol_predio) 
    references predio (id_proceso, rol) 
    on delete cascade on update no action;
*/

alter table linea 
 add constraint fk_lindes
    foreign key (cod_destino) 
    references destino (cod_destino) 
    on delete no action on update no action;

alter table linea 
 add constraint fk_lindep
    foreign key (cod_destino_predio) 
    references destino (cod_destino) 
    on delete no action on update no action;

/*
alter table linea 
 add constraint fk_linpre
    foreign key (id_proceso, rol) 
    references predio (id_proceso, rol) 
    on delete cascade on update no action;
*/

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

-- TODO: agregar FKs hacia tabla proceso!
