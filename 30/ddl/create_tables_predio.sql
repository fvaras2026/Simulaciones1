use avaluo30;

-- drop tables

-- drop table catastro
drop table if exists avaluo30.bien_comun cascade;
drop table if exists avaluo30.cat_giro cascade;
drop table if exists avaluo30.cat_linea cascade;
drop table if exists avaluo30.cat_predio cascade;

-- drop table simulacion
drop table if exists avaluo30.giro_cuota_base cascade;
drop table if exists avaluo30.giro_cuota_sag cascade;
drop table if exists avaluo30.giro_cuota cascade;
drop table if exists avaluo30.linea_avaluo cascade;
drop table if exists avaluo30.linea_construccion cascade;
drop table if exists avaluo30.linea_terreno cascade;
drop table if exists avaluo30.linea_factor cascade;
drop table if exists avaluo30.linea cascade;
drop table if exists avaluo30.predio_exencion_comuna cascade;
drop table if exists avaluo30.predio_exencion_destino cascade;
drop table if exists avaluo30.predio_exencion_factor cascade;
drop table if exists avaluo30.predio_exencion_partes cascade;
drop table if exists avaluo30.predio_exencion_plenos_derechos cascade;
drop table if exists avaluo30.predio_avaluo_exento cascade;
drop table if exists avaluo30.predio_avaluo_bienes_comunes cascade;
drop table if exists avaluo30.predio_avaluo_lineas cascade;
drop table if exists avaluo30.predio_avaluo_partes cascade;
drop table if exists avaluo30.predio_avaluo cascade;
drop table if exists avaluo30.predio cascade;

-- otros
drop table if exists avaluo30.prueba cascade;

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

create table giro_cuota_base (
    -- valores ajustados a la moneda de giro

    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    es_futuro decimal(1,0) not null,

    avaluo_anterior decimal(20,0) not null,
    avaluo_exento_anterior decimal(20,0) not null,
    cuota_comparacion decimal(20,0) not null,
    cuota_base decimal(20,0) not null,    
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,

    piso_avaluo_tasa1 decimal(20,0),
    tasa1 decimal(5,3),
    piso_avaluo_tasa2 decimal(20,0),
    tasa2 decimal(5,3),

    primary key (id_proceso, rol)
);

create table giro_cuota_sag (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp

    -- valores ajustados a la moneda de giro
    parte1 decimal(20,0) not null,
    parte2 decimal(20,0),

    tasa1 decimal(5,3) not null,
    tasa2 decimal(5,3),

    cuota_semestral decimal(20,0) as (
        -- 0.01 porque las tasas son porcentuales
        round(0.01 * (coalesce(tasa1 * parte1, 0) + coalesce(tasa2 * parte2, 0)))
        -- 0.5 para pasar de anual a semestral
        * 0.5),

    cuota_anual decimal(20,0) as (
        2 * cuota_semestral),

    primary key (id_proceso, rol)
);

create table giro_cuota (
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
        case when bam_aplica = 1 then neta_bam else neta_calc end),

    adicional decimal(20,0) as (
        case when bam_aplica = 1 then adicional_bam else adicional_calc end),

    sobretasa decimal(20,0) as (
        case when bam_aplica = 1 then sobretasa_bam else sobretasa_calc end),

    total decimal(20,0) as (
        neta + adicional + sobretasa),

    concepto varchar(1) as (
        case when bam_aplica = 1          then '4' -- adulto mayor
             when total = 0               then '0' -- cuota = 0
             when es_futuro = 1           then '1' -- sin beneficio
             when neta < sin_alza_gradual then '2' -- alza gradual
             else                              '1' -- sin beneficio
        end),

    primary key (id_proceso, rol, cuota)
);


/*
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
        case when cuota1 = 0 then '0'
             when es_futuro = 1 then '1'
             when bam_aplica = 1 then '4'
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
*/

create table cat_linea (
    id_proceso mediumint not null default -1,
    eac_base varchar(10) not null,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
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
    add rol_actual varchar(15) as (concat(cod_comuna, manzana, num_predio)),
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

create table linea (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    
    -- se toma desde tabla frente (frente.csv)
    frente decimal(8,2),

    -- se toma desde datos_linea_terreno (BRSIMDOSLINEAS.txt, BRSIMPLAPRED.txt)
    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(5,2),

    -- se toma desde factor_comercial (BRSIMCFCCOM.txt)
    factor_guia_comercial decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    -- se toma desde comuna_grupo_comunal, grupo_comunal (...)
    factor_comuna decimal(5,2),
    -- se toma desde condicion_construccion (...)
    factor_condicion decimal(5,2),

    primary key (id_proceso, rol, tipo, num_linea)
);

alter table linea
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end);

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

create table linea_factor (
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

create table linea_terreno (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,

    -- factores terreno
    factor_altura decimal(5,2),
    factor_ah decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_excepcion decimal(4,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),

    valor_unitario decimal(10,0) not null,

    primary key (id_proceso, rol, num_linea)
);

create table linea_construccion (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    num_linea decimal(4,0) not null,

    -- factores construccion
    factor_comuna decimal(5,2),
    factor_condicion decimal(5,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),

    valor_unitario decimal(10,0) not null,

    primary key (id_proceso, rol, num_linea)
);

create table linea_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    superficie decimal(11,2) not null,

    -- avaluo
    valor_unitario decimal(10,0) not null,
    avaluo_calc decimal(20,0) not null, -- valor_unitario * superficie * factores
    factor_actualizacion decimal(7,6),
    avaluo_ajustado decimal(20,0) as (round(avaluo_calc * coalesce(factor_actualizacion, 1))),
    avaluo_ext decimal(20,0),
    avaluo decimal(20,0) as (coalesce(avaluo_ext, avaluo_ajustado)),
    primary key (id_proceso, rol, tipo, num_linea)
);

alter table linea_avaluo
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end);

create table cat_predio (
    id_proceso mediumint not null default -1,
    rol varchar(15) not null,        -- rol cnp
    cod_comuna varchar(5) not null,  -- comuna actual
    manzana varchar(5) not null,     -- manzana actual
    num_predio varchar(5) not null,  -- predio actual
    rol_padre varchar(15),
    num_partes int,
    direccion varchar(100),
    propietario varchar(100),
    direccion_postal varchar(100),
    cod_comuna_postal varchar(5),
    cod_postal varchar(5),
    rut_propietario varchar(20),
    distancia_camino mediumint,
    eac_base varchar(10),
    tipo varchar(5) check (tipo is null or tipo in ('BC','CO','PA','PL','RI','RP')) comment 'BC (bien comun), CO (copropiedad: asociado a bienes comunes), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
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

create table predio (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    cod_comuna varchar(5) not null,  -- comuna actual
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    primary key (id_proceso, rol)
);

alter table predio
    add cod_comuna_cnp varchar(5) as (substr(rol, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol, 11, 5));

alter table predio add index idx_prediop_cmn(id_proceso, cod_comuna);

create table predio_avaluo_lineas (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    num_lineas_terreno mediumint not null,
    num_lineas_construccion mediumint not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) as (avaluo_terreno + avaluo_construccion),
    primary key (id_proceso, rol)
);

create table predio_avaluo_bienes_comunes (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    num_bienes_comunes mediumint not null,
    avaluo decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table predio_avaluo_partes (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    num_partes mediumint not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo decimal(20,0) as (avaluo_terreno + avaluo_construccion),
    primary key (id_proceso, rol)
);

create table predio_avaluo (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    tipo varchar(5) not null,
    num_lineas_terreno mediumint not null,
    num_lineas_construccion mediumint not null,
    num_bienes_comunes mediumint,
    num_partes mediumint,
    avaluo_terreno_lineas decimal(20,0) not null,
    avaluo_construccion_lineas decimal(20,0) not null,
    avaluo_terreno_partes decimal(20,0),
    avaluo_construccion_partes decimal(20,0),
    avaluo_bienes_comunes decimal(20,0),
    avaluo_global decimal(20,0),
    factor_avaluo_global decimal(9,6),
    
    avaluo_calc decimal(20,0) not null,
    avaluo_ext decimal(20,0),
    
    avaluo_terreno decimal(20,0) as (avaluo_terreno_lineas + coalesce(avaluo_terreno_partes, 0)),
    avaluo_construccion decimal(20,0) as (avaluo_construccion_lineas + coalesce(avaluo_construccion_partes, 0)),
    avaluo decimal(20,0) as (coalesce(avaluo_ext, avaluo_calc)),

    primary key (id_proceso, rol)
);

create table predio_exencion_factor (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    factor_exencion1 decimal(10,6),
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    factor_exencion2 decimal(10,6),

    factor_exencion decimal(10,6) as (
        greatest(coalesce(factor_exencion1, 0), coalesce(factor_exencion2, 0))),
    avaluo_exento decimal(20,0) as (
        factor_exencion * avaluo),
    cod_exencion varchar(5) as (
        case factor_exencion
             when 0 then null
             when factor_exencion1 then cod_exencion1
             when factor_exencion2 then cod_exencion2
             else null
        end),
    ano_exencion decimal(4,0) as (
        case factor_exencion
             when 0 then null
             when factor_exencion1 then ano_exencion1
             when factor_exencion2 then ano_exencion2
             else null
        end),

    primary key (id_proceso, rol)
);

create table predio_exencion_comuna (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_comuna varchar(5) not null,
    cod_destino varchar(5),
    tasa decimal(5,3) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table predio_exencion_destino (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    cod_comuna varchar(5),
    cod_destino varchar(5) not null,
    tasa decimal(5,3) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table predio_exencion_partes (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table predio_exencion_plenos_derechos (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    primary key (id_proceso, rol)
);

create table predio_avaluo_exento (
    id_proceso mediumint not null,
    rol varchar(15) not null,        -- rol cnp
    avaluo_exento decimal(20,0) not null,
    avaluo_exento_comuna decimal(20,0),
    avaluo_exento_destino decimal(20,0),
    avaluo_exento_factor decimal(20,0),
    avaluo_exento_partes decimal(20,0),
    avaluo_exento_plenos_derechos decimal(20,0),

    tipo_avaluo_exento varchar(5) as (
        case avaluo_exento
             when avaluo_exento_comuna          then 'COMNA'
             when avaluo_exento_destino         then 'DESTN'
             when avaluo_exento_factor          then 'FACTR'
             when avaluo_exento_partes          then 'PARTE'
             when avaluo_exento_plenos_derechos then 'PLEDE'
             else ''
        end),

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

-- create foreign keys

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
-- TODO: agregar FKs en predio, linea, etc.
