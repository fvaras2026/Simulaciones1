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
             when coalesce(factor_frente_fondo_1, -1) != coalesce(factor_frente_fondo_2, -1) then 0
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
             -- when coalesce(cod_condicion_1,             '-') != coalesce(cod_condicion_1,             '-') then 0
             when coalesce(factor_condicion_1,           -1) != coalesce(factor_condicion_2,           -1) then 0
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
    factores_iguales decimal(1,0) not null,
    avaluo decimal(20,0),
    avaluo_exento decimal(20,0),
    
    primary key (id_simulacion_1, id_simulacion_2, rol),
    index idx_precmp_rol(rol)
);
