/* drop tables */
drop table if exists sim_linea_comp cascade;
drop table if exists sim_predio_comp cascade;

create table sim_linea_comp(
    id_simulacion_1 mediumint not null,
    id_simulacion_2 mediumint not null,
    rol varchar(15) not null,
    rol_actual varchar(15) not null,
    tipo varchar(5) not null,
    tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    num_linea decimal(4,0) not null,
    cod_comuna varchar(5),
    cod_comuna_actual varchar(5),
    
    -- datos terreno
    cod_ah_1 varchar(6),
    cod_ah_2 varchar(6),
    factor_altura_1 decimal(5,2),
    factor_altura_2 decimal(5,2),
    factor_comuna_ah_1 decimal(5,2),
    factor_comuna_ah_2 decimal(5,2),
    cod_excepcion_1 varchar(5),
    cod_excepcion_2 varchar(5),
    factor_excepcion_1 decimal(4,2),
    factor_excepcion_2 decimal(4,2),
    factor_frente_fondo_1 decimal(5,2),
    factor_frente_fondo_2 decimal(5,2),
    factor_guia_terreno_1 decimal(5,2),
    factor_guia_terreno_2 decimal(5,2),
    factor_superficie_1 decimal(5,2),
    factor_superficie_2 decimal(5,2),
    factor_terreno_1 decimal(5,2),
    factor_terreno_2 decimal(5,2),

    -- datos construccion
    factor_depreciacion_1 decimal(6,3),
    factor_depreciacion_2 decimal(6,3),
    factor_guia_comercial_1 decimal(6,2),
    factor_guia_comercial_2 decimal(6,2),
    factor_corrector_comercial_1 decimal(6,2),
    factor_corrector_comercial_2 decimal(6,2),
    factor_comunal_1 decimal(5,2),
    factor_comunal_2 decimal(5,2),
    factor_otros_1 decimal(6,2),
    factor_otros_2 decimal(6,2),
    cod_condicion_1 varchar(5),
    cod_condicion_2 varchar(5),
    factor_condicion_1 decimal(5,2),
    factor_condicion_2 decimal(5,2),
    
    factores_terreno_iguales decimal(1,0) as (
        case when coalesce(cod_ah_1,             '-') != coalesce(cod_ah_2,             '-') then 0
             when coalesce(factor_altura_1,       -1) != coalesce(factor_altura_2,       -1) then 0
             -- when coalesce(factor_comuna_ah_1,    -1) != coalesce(factor_comuna_ah_2,    -1) then 0
             -- when coalesce(cod_excepcion_1,      '-') != coalesce(cod_excepcion_2,      '-') then 0
             when coalesce(factor_excepcion_1,    -1) != coalesce(factor_excepcion_2,    -1) then 0
             when cod_ah_1 is not null and coalesce(factor_frente_fondo_1, -1) != coalesce(factor_frente_fondo_2, -1) then 0
             when coalesce(factor_guia_terreno_1, -1) != coalesce(factor_guia_terreno_2, -1) then 0
             when coalesce(factor_superficie_1,   -1) != coalesce(factor_superficie_2,   -1) then 0
             when coalesce(factor_terreno_1,      -1) != coalesce(factor_terreno_2,      -1) then 0
             else 1
        end
    ),
    
    factores_construccion_iguales decimal(1,0) as (
        case when coalesce(factor_depreciacion_1,        -1) != coalesce(factor_depreciacion_2,        -1) then 0
             when coalesce(factor_guia_comercial_1,      -1) != coalesce(factor_guia_comercial_2,      -1) then 0
             when coalesce(factor_corrector_comercial_1, -1) != coalesce(factor_corrector_comercial_2, -1) then 0
             when coalesce(factor_comunal_1,             -1) != coalesce(factor_comunal_2,             -1) then 0
             when coalesce(factor_otros_1,               -1) != coalesce(factor_otros_2,               -1) then 0
             when coalesce(cod_condicion_1,             '-') != coalesce(cod_condicion_1,             '-') then 0
             -- when coalesce(factor_condicion_1,           -1) != coalesce(factor_condicion_2,           -1) then 0
             else 1
        end
    ),

    factores_iguales decimal(1,0) as (factores_terreno_iguales * factores_construccion_iguales),
    
    avaluo_1 decimal(20,0),
    avaluo_2 decimal(20,0),
    
    primary key (id_simulacion_1, id_simulacion_2, rol, tipo, num_linea),
    index idx_lincmp_linea(rol, tipo, num_linea)
);

create table sim_predio_comp(
    id_simulacion_1 mediumint not null,
    id_simulacion_2 mediumint not null,
    rol varchar(15) not null,
    rol_actual varchar(15) not null,
    tipo varchar(5),
    cod_comuna varchar(5) not null,
    cod_comuna_actual varchar(5) not null,
    cod_destino varchar(5) not null,
    factores_iguales decimal(1,0) not null,
    avaluo_1 decimal(20,0),
    avaluo_2 decimal(20,0),
    dif_avaluo decimal(20,0) as (abs(avaluo_1 - avaluo_2)),
    dif_porc_avaluo decimal(20,4) as (
        case when dif_avaluo = 0 then 0
             when coalesce(avaluo_1, avaluo_2, 0) = 0 then 0
             else dif_avaluo / coalesce(avaluo_1, avaluo_2)
        end),
    avaluo_exento_1 decimal(20,0),
    avaluo_exento_2 decimal(20,0),
    dif_avaluo_exento decimal(20,0) as (abs(avaluo_exento_1 - avaluo_exento_2)),
    dif_porc_avaluo_exento decimal(20,4) as (
        case when dif_avaluo_exento = 0 then 0
             when coalesce(avaluo_exento_1, avaluo_exento_2, 0) = 0 then 0
             else dif_avaluo_exento / coalesce(avaluo_exento_1, avaluo_exento_2)
        end),

    avaluo_vigente_1 decimal(20,0),
    avaluo_vigente_2 decimal(20,0),
    avaluo_exento_vigente_1 decimal(20,0),
    avaluo_exento_vigente_2 decimal(20,0),

    tasa_menor_vigente decimal(5,3),
    tasa_mayor_vigente decimal(5,3),
    tasa_menor decimal(5,3),
    tasa_mayor decimal(5,3),
    avaluo_cambio_tasa_vigente decimal(20,0),
    avaluo_cambio_tasa decimal(20,0),
    factor_actualizacion decimal(7,6),

    cont_adicional_1 decimal(20,0),
    cont_adicional_2 decimal(20,0),
    aplica_sobretasa decimal(1),
    cont_sobretasa_1 decimal(20,0),
    cont_sobretasa_2 decimal(20,0),
    cont_neta_bam_1 decimal(20,0),
    cont_neta_bam_2 decimal(20,0),
    cont_adicional_bam_1 decimal(20,0),
    cont_adicional_bam_2 decimal(20,0),
    cont_sobretasa_bam_1 decimal(20,0),
    cont_sobretasa_bam_2 decimal(20,0),

    cuota_comparacion_1 decimal(20),
    cuota_comparacion_2 decimal(20),
    cuota_base_1 decimal(20),
    cuota_base_2 decimal(20),
    cuota_sin_benef_alza_gradual_1 decimal(20),
    cuota_sin_benef_alza_gradual_2 decimal(20),
    cuota_neta_1 decimal(20),
    cuota_neta_2 decimal(20),
    cuota1_1 decimal(20),
    cuota1_2 decimal(20),
    cuota2_1 decimal(20),
    cuota2_2 decimal(20),

    situacion_avaluo varchar(100) default '-',
    situacion_avaluo_exento varchar(100) default '-',
    situacion_cuota_comp varchar(100) default '-',
    situacion_cuota_base varchar(100) default '-',
    situacion_cuota_sin_benef_ag varchar(100) default '-',
    situacion_cuota1 varchar(100) default '-',
    situacion_cuota2 varchar(100) default '-',
    
    primary key (id_simulacion_1, id_simulacion_2, rol),
    index idx_precmp_rol(rol),
    index idx_precmp_sia(situacion_avaluo),
    index idx_precmp_sie(situacion_avaluo_exento),
    index idx_precmp_scc(situacion_cuota_comp),
    index idx_precmp_scb(situacion_cuota_base),
    index idx_precmp_scs(situacion_cuota_sin_benef_ag),
    index idx_precmp_sc1(situacion_cuota1),
    index idx_precmp_sc2(situacion_cuota2)
);

create table diferencia(
    id_simulacion_1 mediumint not null,
    id_simulacion_2 mediumint not null,
    rol varchar(15) not null,
    rol_actual varchar(15),
    tipo varchar(5),
    cod_comuna varchar(5),
    cod_comuna_actual varchar(5),
    tipo_linea varchar(5),
    num_linea decimal(4,0),
    tipo_construccion decimal(1,0) as (case when tipo_linea = 'CO' then 1 else 0 end), 
    tipo_terreno decimal(1,0) as (case when tipo_linea in ('TA','TN') then 1 else 0 end),
    monto_diferencia decimal(20),
    situacion varchar(100),
    dif_factores_terreno decimal(1,0) not null default 0,
    dif_factores_construccion decimal(1,0) not null default 0,
    dif_terreno decimal(1,0) not null default 0,
    dif_construccion decimal(1,0) not null default 0,
    dif_predio decimal(1,0) not null default 0,
    dif_exencion decimal(1,0) not null default 0,
    index idx_dif(rol)
);
