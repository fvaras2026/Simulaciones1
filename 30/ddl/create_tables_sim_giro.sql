use av30_simulacion;

-- drop tables

-- drop table simulacion
/*
drop table if exists av30_simulacion.cuota_base cascade;
drop table if exists av30_simulacion.cuota_sag cascade;
drop table if exists av30_simulacion.cuota_semestral cascade;
drop table if exists av30_simulacion.tasas cascade;
*/

-- create tables

create table av30_simulacion.tasas (
    id_proceso mediumint not null,
    cod_destino varchar(5) not null,
    avaluo_desde decimal(20,0) not null, -- moneda EAC (que puede diferir de moneda simulacion)
    avaluo_hasta decimal(20,0),          -- moneda EAC (que puede diferir de moneda simulacion)
    tasa decimal(5,3) not null,
    foreign key fk_tasa_proc(id_proceso) references av30_proceso.proceso(id),
    primary key (id_proceso, cod_destino, avaluo_desde)
);

-- para simulaciones de tipo 0, en que la tasa depende del EAC base
create table av30_simulacion.tasas_eac (
    id_proceso mediumint not null,
    eac varchar(5) not null,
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

    /*
    avaluo_anterior_moneda_eac decimal(20,0),
    avaluo_exento_anterior_moneda_eac decimal(20,0),
    avaluo_moneda_eac decimal(20,0) not null,
    avaluo_exento_moneda_eac decimal(20,0) not null,
    */

    avaluo_anterior decimal(20,0),
    avaluo_exento_anterior decimal(20,0),
    cuota_comparacion decimal(20,0),
    cuota_base_calc decimal(20,0) not null,    
    cuota_base decimal(20,0) as (case when es_futuro = 0 then cuota_base_calc else 0 end),

    /*
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,

    piso_avaluo_tasa1 decimal(20,0) not null,
    tasa1 decimal(5,3) not null,
    piso_avaluo_tasa2 decimal(20,0),
    tasa2 decimal(5,3),

    -- parte1 decimal(20,0) not null,
    -- parte2 decimal(20,0),

    -- si piso_avaluo_tasa2 is null -> parte1 = max(0, avaluo_total - max(avaluo_exento, piso_avaluo_tasa1))
    parte1 decimal(20,0) as (
        greatest(0,
                 least(avaluo, coalesce(piso_avaluo_tasa2, avaluo))
                 - greatest(coalesce(avaluo_exento, 0), coalesce(piso_avaluo_tasa1, 0))
        )
    ),
    parte2 decimal(20,0) as (
        -- si piso_avaluo_tasa2 is null -> parte2 = max(0, avaluo_total - avaluo_total) = 0
        greatest(0,
                 avaluo
                 - greatest(coalesce(avaluo_exento, 0), coalesce(piso_avaluo_tasa2, avaluo))
        )
    ),

    cuota_sag_calc decimal(20,0) as (
        round(
          (coalesce(tasa1 * parte1, 0) + coalesce(tasa2 * parte2, 0))
          * 0.01 -- las tasas son porcentuales
          * 0.5  -- para pasar de anual a semestral
        )
    ),

    -- cuota_semestral llevada a par
    cuota_sag_semestral decimal(20,0) as (
        round(cuota_sag_calc / 2.0) * 2
    ),

    cuota_sag_anual decimal(20,0) as (
        2 * cuota_sag_semestral
    ),
    */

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