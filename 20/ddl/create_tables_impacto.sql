use avaluo20;

-- drop tables

drop table if exists impacto cascade;

-- create tables

create table impacto
(
    id_proceso mediumint not null,
    alcance varchar(1) not null, -- H, S, T
    eac varchar(5),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    ajuste_terreno decimal(5,2),
    ajuste_construccion decimal(5,2),
    ajuste_avaluo_global decimal(5,2),
    exencion_habitacional decimal(20,0),
    monto_cambio_tasa decimal(20,0),
    valor_uf decimal(8,2),
    valor_dolar decimal(8,2),
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    avaluo_total decimal(20,0),
    contribucion_neta decimal(20,0),
    contribucion_neta_comparacion decimal(20,0),
    contribucion_neta_usd decimal(20,2),
    recargo_0025 decimal(20,0),
    sobretasa_sne decimal(20,0),
    contribucion_total decimal(20,0),
    num_predios decimal(20,0),
    num_predios_afectos decimal(20,0),
    -- prc_predios_afectos decimal(20,0) as (num_predios_afectos / num_predios),
    num_predios_exentos decimal(20,0) as (num_predios - num_predios_afectos),
    -- prc_predios_exentos decimal(20,0) as (num_predios_exentos / num_predios),
    num_predios_sobretasa_sne decimal(20,0),
    num_predios_omitidos decimal(20,0),
    num_predios_ah_sss999_zzzsbc decimal(20,0), 
    num_predios_alza_gradual_1 decimal(20,0),
    num_predios_alza_gradual_2 decimal(20,0),
    num_predios_alza_gradual_8 decimal(20,0),
    num_predios_sin_alza_gradual decimal(20,0),
    num_predios_avaluo_igual decimal(20,0),
    num_predios_contrib_neta_igual decimal(20,0),
    num_predios_contrib_neta_sube decimal(20,0),
    num_predios_contrib_neta_sube_sin_ag decimal(20,0),
    num_predios_contrib_neta_baja decimal(20,0),
    contribucion_neta_promedio decimal(20,0),
    contribucion_total_promedio decimal(20,0),
    contribucion_neta_alza_gradual_1 decimal(20,0),
    contribucion_neta_alza_gradual_2 decimal(20,0),
    contribucion_neta_sin_ag decimal(20,0),
    contribucion_neta_sube decimal(20,0),
    contribucion_neta_sube_sin_ag decimal(20,0),
    contribucion_neta_baja decimal(20,0),
    contribucion_neta_baja_sin_ag decimal(20,0),
    perdida_alza_gradual_1 decimal(20,0),
    perdida_alza_gradual_2 decimal(20,0),
    -- perdida_alza_gradual_1_2 decimal(20,0) as (perdida_alza_gradual_1 + perdida_alza_gradual_2),
    perdida_alza_gradual_1_8 decimal(20,0),
    promedio_contribucion_m2 decimal(20,0),
    -- por ahora llegamos a linea 51 de informe de impacto
    primary key (id_proceso, alcance)
);
