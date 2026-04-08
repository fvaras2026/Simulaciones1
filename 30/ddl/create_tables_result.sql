-- drop tables
/*
drop table if exists av30_result.linea cascade;
drop table if exists av30_result.predio cascade;
*/

-- create tables

create table av30_result.predio (
    id_proceso mediumint not null,
    rol_cnp varchar(15) not null,
    cod_comuna_actual varchar(5) not null,
    nombre_comuna_actual varchar(100) not null,
    cod_direccion_regional varchar(5) not null,
    nombre_direccion_regional varchar(100) not null,
    manzana_actual varchar(5) not null,
    num_predio_actual varchar(5) not null,
    rol_cnp_padre varchar(15),
    eac_base varchar(10) not null,
    tipo varchar(5) not null,
    tipo_camino varchar(5),
    nombre_camino varchar(100),
    distancia_a_camino decimal(10,2),
    sector varchar(3),
    cod_clase varchar(5),
    tiene_bien_comun decimal(1),
    cod_destino varchar(5) not null,
    nombre_destino varchar(100),
    cod_ubicacion_vigente varchar(5),
    cod_ubicacion_simulacion varchar(5),
    superficie decimal(12,2) not null,
    superficie_agregada decimal(12,2) not null,
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    ah_vigente varchar(6),
    ah_simulacion varchar(6),
    rol_cnp_bc1 varchar(15),
    rol_cnp_bc2 varchar(15),
    es_futuro decimal(1,0) not null,
    es_sne decimal(1,0) not null,
    piso_maximo_catastro decimal(3,0),
    piso_maximo_calculado decimal(3,0),
    rol_superficie_maxima varchar(15),
    num_linea_superficie_maxima int,
    cod_caso_excepcional varchar(5),
    nombre_caso_excepcional varchar(500),
    -- factores terreno (de linea de terreno con superficie maxima)
    factor_altura decimal(5,2),
    factor_caso_excepcional decimal(4,2),
    factor_corrector_terreno decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    -- factor suelo (avaluo agricola), a nivel de predio
    factor_distancia_camino decimal(5,2),
    valor_unitario_terreno decimal(20,4),
    tipo_carta decimal(1),
    -- muestra
    avaluo_muestra_uf decimal(20,6),
    avaluo_muestra_pesos decimal(20,0),
    -- avaluo vigente
    avaluo_terreno_vigente decimal(20,0),
    avaluo_construccion_vigente decimal(20,0),
    avaluo_vigente decimal(20,0),
    -- avaluo simulacion
    avaluo_terreno_hijos decimal(20,0) not null,
    avaluo_terreno decimal(20,0) not null,
    avaluo_construccion_patronal decimal(20,0) not null,
    avaluo_construccion_no_patronal decimal(20,0) not null,
    avaluo_construccion_hijos decimal(20,0) not null,
    avaluo_construccion decimal(20,0) not null,
    avaluo_bc1_total decimal(20,0) not null,
    factor_prorrateo_bc1 decimal(9,6),
    avaluo_bc2_total decimal(20,0) not null,
    factor_prorrateo_bc2 decimal(9,6),
    avaluo_bienes_comunes_terreno decimal(20,0) not null,
    avaluo_bienes_comunes_construccion decimal(20,0) not null,
    avaluo_bienes_comunes decimal(20,0) not null,
    avaluo_global decimal(20,0) not null,
    factor_avaluo_global decimal(9,6),
    avaluo decimal(20,0) not null,
    -- avaluo exento vigente
    avaluo_exento_vigente decimal(20,0) not null,
    -- avaluo exento simulacion
    cod_exencion varchar(5),
    ano_exencion decimal(4,0),
    factor_exencion decimal(10,6),
    fraccion_dfl2 decimal(5,4),
    factor_dfl2_500 decimal(10,8),
    avaluo_exento_lineas decimal(20,0),
    avaluo_exento_comuna decimal(20,0),
    avaluo_exento_destino decimal(20,0),
    avaluo_exento_factor decimal(20,0),
    avaluo_exento_hijos decimal(20,0),
    avaluo_exento_plenos_derechos decimal(20,0),
    avaluo_exento decimal(20,0) not null,
    tipo_avaluo_exento varchar(5),
    -- tasas
    tasa_vig_tramo1 decimal(5,3),
    tasa_vig_tramo2 decimal(5,3),
    tasa_sim_tramo1 decimal(5,3),
    tasa_sim_tramo2 decimal(5,3),
    -- contribucion vigente (cuota semestral)
    cuota_neta_vigente_sin_beneficios decimal(20,0),
    cuota_total_vigente decimal(20,0),
    -- contribucion simulacion (cuota semestral, valores sin beneficios)
    cuota_neta decimal(20,0),
    cuota_adicional decimal(20,0),
    sobretasa decimal(20,0),
    -- contribucion simulacion (cuota semestral, valores con beneficios de adulto mayor y alza gradual)
    cuota_base decimal(20,0),
    cuota_neta_1 decimal(20,0),
    cuota_adicional_1 decimal(20,0),
    sobretasa_1 decimal(20,0),
    cuota_total_1 decimal(20,0),
    concepto_1 varchar(1),
    cuota_neta_2 decimal(20,0),
    cuota_adicional_2 decimal(20,0),
    sobretasa_2 decimal(20,0),
    cuota_total_2 decimal(20,0),
    concepto_2 varchar(1),
    cuota_neta_3 decimal(20,0),
    cuota_adicional_3 decimal(20,0),
    sobretasa_3 decimal(20,0),
    cuota_total_3 decimal(20,0),
    concepto_3 varchar(1),
    cuota_neta_4 decimal(20,0),
    cuota_adicional_4 decimal(20,0),
    sobretasa_4 decimal(20,0),
    cuota_total_4 decimal(20,0),
    concepto_4 varchar(1),
    cuota_neta_5 decimal(20,0),
    cuota_adicional_5 decimal(20,0),
    sobretasa_5 decimal(20,0),
    cuota_total_5 decimal(20,0),
    concepto_5 varchar(1),
    cuota_neta_6 decimal(20,0),
    cuota_adicional_6 decimal(20,0),
    sobretasa_6 decimal(20,0),
    cuota_total_6 decimal(20,0),
    concepto_6 varchar(1),
    cuota_neta_7 decimal(20,0),
    cuota_adicional_7 decimal(20,0),
    sobretasa_7 decimal(20,0),
    cuota_total_7 decimal(20,0),
    concepto_7 varchar(1),
    cuota_neta_8 decimal(20,0),
    cuota_adicional_8 decimal(20,0),
    sobretasa_8 decimal(20,0),
    cuota_total_8 decimal(20,0),
    concepto_8 varchar(1),
    -- llaves
    primary key (id_proceso, rol_cnp),
    foreign key fk_pred_proc (id_proceso)
        references av30_proceso.proceso (id)
);

alter table av30_result.predio
    add cod_comuna_cnp varchar(5) as (substr(rol_cnp, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol_cnp, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol_cnp, 11, 5)),
    add rol_actual varchar(15) as (concat(cod_comuna_actual, manzana_actual, num_predio_actual));

alter table av30_result.predio add index idx_prd_cmn(id_proceso, cod_comuna_actual);
alter table av30_result.predio add index idx_prd_rolact(id_proceso, rol_actual);
alter table av30_result.predio add index idx_prd_cmncnp(id_proceso, cod_comuna_cnp);

create table av30_result.linea (
    id_proceso mediumint not null,
    rol_cnp varchar(15) not null,
    tipo varchar(5) not null,
    num_linea decimal(4,0) not null,
    cod_destino varchar(5),
    superficie decimal(11,2),
    -- datos linea construccion    
    ano_construccion decimal(4,0),
    cod_clase varchar(5),     -- usado tambien por lineas de suelo
    calidad decimal(2,0),
    numero_piso decimal(3,0), -- parece no estar usandose
    cod_condicion varchar(5),
    -- datos linea suelo
    sector varchar(3),
    -- datos linea terreno
    cod_ah_vigente varchar(6),
    cod_ah varchar(6),
    frente decimal(8,2),
    fondo decimal(9,0),
    cuoc_frente_fondo decimal(8,3),
    cod_caso_excepcional varchar(5),
    -- factores terreno
    factor_altura decimal(5,2),
    factor_caso_excepcional decimal(5,2),
    factor_corrector_terreno decimal(5,2),
    factor_frente_fondo decimal(5,2),
    factor_guia_terreno decimal(5,2),
    factor_superficie decimal(5,2),
    -- factores suelo
    factor_distancia_camino decimal(5,2),
    -- factores construccion
    factor_condicion_especial decimal(5,2),
    factor_construccion_altura decimal(6,2),
    factor_corrector_comercial decimal(6,2),
    factor_depreciacion decimal(6,3),
    factor_grupo_comunal decimal(5,2),
    factor_guia_comercial decimal(6,2),
    factor_otros decimal(6,2),
    -- avaluo
    avaluo_vigente decimal(20,0),
    valor_unitario decimal(20,4),
    factor_actualizacion decimal(7,6),
    valor_unitario_actualizado decimal(20,4),
    avaluo decimal(20,0),
    -- avaluo exento
    cod_exencion varchar(5),
    factor_exencion decimal(10,6),
    avaluo_exento decimal(20,0),
    -- llaves
     primary key (id_proceso, rol_cnp, tipo, num_linea),
     foreign key fk_line_proc (id_proceso)
        references av30_proceso.proceso (id)
     -- foreign key fk_line_pred (id_proceso, rol_cnp)
     --   references av30_result.predio (id_proceso, rol_cnp)
);

alter table av30_result.linea
    add cod_comuna_cnp varchar(5) as (substr(rol_cnp, 1, 5)),
    add manzana_cnp varchar(5) as (substr(rol_cnp, 6, 5)),
    add num_predio_cnp varchar(5) as (substr(rol_cnp, 11, 5)),
    add tipo_construccion decimal(1,0) as (case when tipo = 'CO' then 1 else 0 end), 
    add tipo_terreno decimal(1,0) as (case when tipo in ('TA','TN') then 1 else 0 end), 
    add tipo_suelo decimal(1,0) as (tipo_terreno);

alter table av30_result.linea add index idx_lin_cmncnp(id_proceso, cod_comuna_cnp);
