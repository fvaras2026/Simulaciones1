create table admin.bbrr_predio_eac(
    peac_eacs_codigo varchar2(5),
    pnb_comuna_cnp varchar2(5),
    pnb_manzana_cnp varchar2(5),
    pnb_predio_cnp varchar2(5),
    peac_grco_codigo varchar2(5),
    peac_ubicacion varchar2(5),
    peac_dest_codigo varchar2(5),
    peac_ind_exencion_total varchar2(1),
    peac_ind_fallo varchar2(1),
    peac_ind_siniestro varchar2(1),
    peac_ind_otro_1 varchar2(5),
    peac_ind_otro_2 varchar2(5),
    peac_ind_otro_3 varchar2(5),
    peac_avaluo_lin_constr number(20),
    peac_avaluo_lin_tierra number(20),
    peac_avaluo_total number(20),
    peac_avaluo_agroindustrial number(20),
    peac_avaluo_casa_patronal number(20),
    peac_avaluo_exento number(20),
    peac_avaluo_oocc number(20),
    peac_avaluo_global number(20),
    peac_avaluo_redondeo number(20),
    peac_tiex_codigo1 varchar2(5),
    peac_agno_term_exencion1 number(4,0),
    peac_tiex_codigo2 varchar2(5),
    peac_agno_term_exencion2 number(4),
    peac_peri_agno_vig_desde number(4),
    peac_peri_semestre_vig_desde number(1),
    peac_peri_agno_vig_hasta number(4),
    peac_peri_semestre_vig_hasta number(1),
    peac_dile_codigo_dispo1 varchar2(5),
    peac_dile_codigo_dispo2 varchar2(5),
    peac_dile_codigo_dispo3 varchar2(5),
    peac_dile_codigo_dispo4 varchar2(5),
    peac_dile_codigo_dispo5 varchar2(5),
    peac_dile_codigo_dispo6 varchar2(5),
    peac_superficie_lin_tierra number(12,2),
    peac_dole_regional varchar2(5),
    peac_dole_numero varchar2(10),
    peac_dole_agno number(4),
    peac_dole_fecha_emision varchar2(10),
    peac_contr_ultima_resol varchar2(20),
    peac_mov_tipo_movimiento varchar2(10),
    peac_mov_unidad varchar2(10),
    peac_mov_agno number(4),
    peac_mov_folio varchar2(10),
    peac_mov_fecha_fiscalizacion varchar2(10),
    peac_mov_fecha_formulario varchar2(10),
    cont_rut_fiscalizador varchar2(10),
    cont_dv_fiscalizador varchar2(1),
    peac_mov_rut_fiscalizador varchar2(10),
    peac_mov_dv_fiscalizador varchar2(1),
    peac_mov_clave_peticion varchar2(10),
    peac_mov_folio_peticion varchar2(10),
    peac_mov_fecha_peticion varchar2(10),
    peac_mov_codigo_peticion varchar2(10),
    peac_mto_exencion_casa_patronal varchar2(10),
    peac_agno_termino_oomm number(4),
    peac_distancia_a_camino number(10),
    peac_porc_ajuste number(5,2),
    peac_mosaico varchar2(10),
    peac_tica_codigo varchar2(5),
    peac_ind_otro_4 varchar2(5),
    peac_tian_codigo varchar2(5),
    pren_comuna_cnp_padre varchar2(5),
    pren_manzana_cnp_padre varchar2(5),
    pren_predio_cnp_padre varchar2(5),
    peac_ind_renovacion_urbana varchar2(5),
    peac_ind_padre_hijo varchar2(5),
    peac_ind_copropiedad varchar2(5),
    peac_rnur_numero number(10),
    peac_ultima_linea_tierra number(4),
    peac_ultima_linea_cons varchar2(10),
    peac_tipo_exencion varchar2(5),
    peac_agno_calculo_exencion number(4),
    peac_sem_calculo_exencion varchar2(1),
    peac_tiop_codigo varchar2(5),
    peac_tiex_porc_exen1 number(5,2),
    peac_tiex_porc_exen2 number(5,2),
    peac_ortofoto varchar2(10),
    peac_huso varchar2(10),
    peac_utm_este number(10),
    peac_utm_norte number(10),
    peac_bc_tipo_coprop varchar2(5),
    peac_causal_anu_stasa varchar2(5),
    peac_cas_anu_ano number(4),
    peac_cas_anu_sem number(1),
    peac_causal_apli_stasa varchar2(5),
    peac_cas_ini_ano number(4),
    peac_cas_ini_sem number(1),
    peac_cas_ter_ano number(4),
    peac_cas_ter_sem number(1),
    peac_cas_decrmu_num varchar2(10),
    peac_cas_decrmu_ano number(4),
    peac_piso_maximo number(4),
    peac_marca_munic_1 varchar2(10),
    peac_marca_munic_2 varchar2(10),
    peac_marca_munic_3 varchar2(10),
    peac_marca_munic_4 varchar2(10),
    peac_subdestino varchar2(10),
    peri_agno_mes number(6),
    peac_fecha_carga_dw varchar2(30),
    comuna as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana as (lpad(pnb_manzana_cnp, 5, '0')),
    predio as (lpad(pnb_predio_cnp, 5, '0')),
    rol as (lpad(pnb_comuna_cnp, 5, '0')  ||
            lpad(pnb_manzana_cnp, 5, '0') ||
            lpad(pnb_predio_cnp, 5, '0')),
    comuna_padre as (
        case when trim(pren_comuna_cnp_padre) = '' then null else lpad(pren_comuna_cnp_padre, 5, '0') end),
    manzana_padre as (
        case when trim(pren_manzana_cnp_padre) = '' then null else lpad(pren_manzana_cnp_padre, 5, '0') end),
    predio_padre as (
        case when trim(pren_predio_cnp_padre) = '' then null else lpad(pren_predio_cnp_padre, 5, '0') end),
    rol_padre as (case when trim(pren_comuna_cnp_padre) = '' then null else lpad(pren_comuna_cnp_padre, 5, '0') end || 
                  case when trim(pren_manzana_cnp_padre) = '' then null else lpad(pren_manzana_cnp_padre, 5, '0') end ||
                  case when trim(pren_predio_cnp_padre) = '' then null else lpad(pren_predio_cnp_padre, 5, '0') end),
    constraint prds_pk primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)
);

grant select on admin.bbrr_predio_eac to avl_catastro;

create index admin.idx_prds_cmn on admin.bbrr_predio_eac(comuna);
create index admin.idx_prds_rol on admin.bbrr_predio_eac(rol);

create table admin.bbrr_maestro_lineas (
    peac_eacs_codigo varchar2(5),
    pnb_comuna_cnp varchar2(5),
    pnb_manzana_cnp varchar2(5),
    pnb_predio_cnp varchar2(5),
    lp_tipo_linea varchar2(1),
    lp_numero number(4),
    lp_avaluo_total number(20),
    lp_agno_construccion number(4),
    lp_superficie_volumen number(12,2),    -- superficie o volumen de la linea
    lp_numero_pisos number(4),             -- numero de pisos de linea de construccion
    lp_coef_guia_com number(6,2),
    lp_coef_corrector_com number(6,2),
    lp_otro_coef number(6,2),              -- otro coeficiente
    lp_superficie number(12,2),            -- superficie de linea de tierra segun tipo (Ha o m2)
    lp_coef_guia number(6,2),              -- coeficiente guia terreno no agricola
    lp_frente number(8,2),
    lp_fondo number(9),
    lp_coef_uso_exclusivo number(5,2),
    lp_coef_corrector_terr number(5,2),
    lp_coes_codigo varchar2(5),            -- codigo condicion especial
    lp_tiex_codigo varchar2(5),            -- identificador exencion
    lp_zdcs_codigo varchar2(6),            -- area homogenea para EAC 7, zona caracteristicas similares para EAC 04
    lp_dest_codigo varchar2(5),            -- destino
    lp_caco_codigo number(3),              -- calidad de construccion
    lp_clco_codigo varchar2(5),            -- clase de construccion
    lp_esco_codigo varchar2(5),            -- estado conservacion
    lp_seco_codigo varchar2(3),            -- sector comuna
    lp_clss_codigo varchar2(5),            -- subclase de suelo
    lp_coef_edad_construccion number(6,3),
    lp_aj_superf number(5,2),              -- ajuste superficie (terreno)
    lp_aj_frefondo number(5,2),            -- ajuste frente fondo (terreno)
    lp_aj_altura number(5,2),
    lp_aj_cexcep_fac number(5,2),          -- ajuste caso excepcional (terreno)
    lp_aj_cexcep_cod varchar2(5),          -- codigo ajuste caso excepcional (terreno)
    lp_fecha_carga_dw varchar2(30),
    peri_agno_mes number(6),
    comuna as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana as (lpad(pnb_manzana_cnp, 5, '0')),
    predio as (lpad(pnb_predio_cnp, 5, '0')),
    rol as (lpad(pnb_comuna_cnp, 5, '0') || lpad(pnb_manzana_cnp, 5, '0') || lpad(pnb_predio_cnp, 5, '0')),
    constraint lins_pk primary key (peac_eacs_codigo, pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp, lp_tipo_linea, lp_numero)
);

grant select on admin.bbrr_maestro_lineas to avl_catastro;

create index admin.idx_lins_cmn on admin.bbrr_maestro_lineas(comuna);
create index admin.idx_lins_rol on admin.bbrr_maestro_lineas(rol);

create table admin.bbrr_bienes_comunes (
    peac_eacs_codigo varchar2(10),
    peac_pren_comuna_cnp varchar2(5),
    peac_pren_manzana_cnp varchar2(5),
    peac_pren_predio_cnp varchar2(5),
    peac_pren_comuna_cnp_bc varchar2(5),
    peac_pren_manzana_cnp_bc varchar2(5),
    peac_pren_predio_cnp_bc varchar2(5),
    pb_coef_prorrateo number(8,6),
    pb_posicion varchar2(1),
    pb_fecha_carga_dw varchar2(50),
    peri_agno_mes number(6),
    -- columnas calculadas
    comuna as (lpad(peac_pren_comuna_cnp, 5, '0')),
    manzana as (lpad(peac_pren_manzana_cnp, 5, '0')),
    predio as (lpad(peac_pren_predio_cnp, 5, '0')),
    rol as (lpad(peac_pren_comuna_cnp, 5, '0') || 
            lpad(peac_pren_manzana_cnp, 5, '0') || 
            lpad(peac_pren_predio_cnp, 5, '0')),
    comuna_bc as (lpad(peac_pren_comuna_cnp_bc, 5, '0')),
    manzana_bc as (lpad(peac_pren_manzana_cnp_bc, 5, '0')),
    predio_bc as (lpad(peac_pren_predio_cnp_bc, 5, '0')),
    rol_bc as (lpad(peac_pren_comuna_cnp_bc, 5, '0') || 
               lpad(peac_pren_manzana_cnp_bc, 5, '0') || 
               lpad(peac_pren_predio_cnp_bc, 5, '0'))
);

grant select on admin.bbrr_bienes_comunes to avl_catastro;

create table admin.bbrr_giro_semestral (
    comuna_actual varchar2(5),
    manzana_actual varchar2(5),
    predio_actual varchar2(5),
    neta_sem number(20),
    adicional_sem number(20),
    sobretasa_sem number(20),
    sobret_0275_sem number(20),
    aseo_sem number(20),
    -- columnas calculadas
    comuna as (lpad(comuna_actual, 5, '0')),
    manzana as (lpad(manzana_actual, 5, '0')),
    predio as (lpad(predio_actual, 5, '0')),
    rol as (lpad(comuna_actual, 5, '0') || 
            lpad(manzana_actual, 5, '0') || 
            lpad(predio_actual, 5, '0'))
);

grant select on admin.bbrr_giro_semestral to avl_catastro;

create index admin.idx_giro_cmn on admin.bbrr_giro_semestral(comuna);
create index admin.idx_giro_rol on admin.bbrr_giro_semestral(rol);

create table admin.coef_superficie (
    comuna varchar2(5),
    area_homogenea varchar2(6),
    superficie_desde number(12),
    superficie_hasta number(12),
    coeficiente number(5,2)
);

grant select on admin.coef_superficie to avl_param;

create table admin.datos_terreno_predio (
    datos varchar2(31),
    -- columnas calculadas
    rol                   as (          substr(datos,  1, 15)),
    area_homogenea        as (          substr(datos, 16,  6)),
    coef_guia_terreno     as (to_number(substr(datos, 22,  4)) / 100.0),
    coef_caso_excepcional as (to_number(substr(datos, 26,  4)) / 100.0),
    cod_caso_excepcional  as (          substr(datos, 30,  2))
);

create index admin.idx_dtpr on admin.datos_terreno_predio(rol);

grant select on admin.datos_terreno_predio to avl_param;

create table admin.datos_terreno_linea (
    comuna varchar2(15),
    manzana varchar2(15),
    predio varchar2(15),
    linea number(4),
    area_homogenea varchar2(6),
    cod_caso_excepcional varchar2(5),
    coef_caso_excepcional number(4,2),
    coef_guia_terreno number(4,2),
    rol as (lpad(comuna, 5, '0') || 
            lpad(manzana, 5, '0') || 
            lpad(predio, 5, '0'))
);

create index admin.idx_dtln on admin.datos_terreno_linea(rol);

grant select on admin.datos_terreno_linea to avl_param;

create table admin.predio (
    comuna varchar2(5),
    manzana varchar2(5),
    predio varchar2(5),
    rol as (lpad(comuna, 5, '0') || 
            lpad(manzana, 5, '0') || 
            lpad(predio, 5, '0'))
);

grant select on admin.predio to avl_param;
grant select on admin.rol to avl_param;

create table admin.rol (
    rol varchar2(15)
);

create table admin.ubicacion (
    comuna varchar2(5),
    manzana varchar2(5),
    predio varchar2(5),
    rol as (lpad(comuna, 5, '0') || 
            lpad(manzana, 5, '0') || 
            lpad(predio, 5, '0')),
    ubicacion varchar2(1)
);

grant select on admin.ubicacion to avl_param;

create table admin.valor_terreno (
    comuna varchar2(5),
    area_homogenea varchar2(6),
    valor number(20,4)
);

grant select on admin.valor_terreno to avl_param;

create table admin.linea_terreno (
    rol_cnp varchar2(15) not null,
    linea number(4) not null,
    coef_altura number(5,2),
    coef_area_homogenea number(5,2),
    coef_corrector_terreno number(5,2),
    coef_caso_excepcional number(5,2),
    coef_frente_fondo number(5,2),
    coef_guia_terreno number(5,2),
    coef_superficie number(5,2),
    coef_rebaja_camino number(5,2),
    valor_unitario number(20,4) not null,
    constraint ltpk primary key (rol_cnp, linea)
);

create table admin.predio_omitido (
    rol_cnp varchar2(15) not null,
    eliminado number(1) default 0,
    primary key (rol_cnp)
);

create table admin.sobretasa (
    rol_cnp varchar2(15) not null,
    sobretasa number(20) not null,
    primary key (rol_cnp)
);

-- AQUI VOY ...

create table av30_stage.predio_ext (
    pnb_comuna_cnp varchar2(5),
    pnb_manzana_cnp varchar2(5),
    pnb_predio_cnp varchar2(5),
    pnb_ind_existencia varchar2(1),
    pnb_agno_vigencia number(4,0),
    pnb_sem_vigencia number(1,0),
    pnb_fojas_cbr varchar2(10),
    pnb_numero_cbr number(10,0),
    pnb_agno_cbr number(4,0),
    pnb_fecha_cbr varchar2(10),
    pnb_comu_codigo_postal varchar2(10),
    pnb_cod_postal_postal varchar2(10),
    pnb_cod_postal_predial varchar2(10),
    pnb_direccion_postal varchar2(100),
    pnb_direccion_predial varchar2(100),
    pnb_pob_villa_predial varchar2(100),
    pnb_cont_rut varchar2(10),
    pnb_cont_dv varchar2(1),
    pnb_prop_rut varchar2(10),
    pnb_prop_dv_rut varchar2(1),
    pnb_prop_nombre varchar2(100),
    pnb_comuna_cnp_matriz varchar2(5),
    pnb_manzana_cnp_matriz varchar2(5),
    pnb_predio_cnp_matriz varchar2(5),
    pnb_comuna_actual varchar2(5),
    pnb_manzana_actual varchar2(5),
    pnb_predio_actual varchar2(5),
    pnb_ultimo_eac_aplicado varchar2(5),
    pnb_pago_contribucion varchar2(5),
    pnb_perm_edif_num varchar2(10),
    pnb_perm_edif_fecha varchar2(10),
    pnb_recep_num varchar2(10),
    pnb_recep_fecha varchar2(10),
    pnb_decre_term_num varchar2(10),
    pnb_decre_term_fecha varchar2(10),
    peri_agno_mes number(6,0),
    pnb_fecha_carga_dw varchar2(30),
    comuna varchar2(5) as (lpad(pnb_comuna_cnp, 5, '0')),
    manzana varchar2(5) as (lpad(pnb_manzana_cnp, 5, '0')),
    predio varchar2(5) as (lpad(pnb_predio_cnp, 5, '0')),
    rol varchar2(15) as (concat(comuna, manzana, predio)),
    primary key(pnb_comuna_cnp, pnb_manzana_cnp, pnb_predio_cnp)
);

alter table av30_stage.predio_ext add index idx_stgprx_rol(rol);

create table av30_stage.datos_terreno_predio (
    rol varchar2(15) not null,
    cod_ah varchar2(6),
    cod_excepcion varchar2(5),
    factor_excepcion number(4,2),
    factor_guia_terreno number(4,2),
    primary key (rol)
);

----
create table av30_stage.datos_terreno_predio (
    rol varchar2(15) not null,
    cod_ah varchar2(6),
    cod_excepcion varchar2(5),
    factor_excepcion number(4,2),
    factor_guia_terreno number(4,2),
    primary key (rol)
);

create table av30_stage.valor_suelo (
    vers varchar2(2) not null, 
    cod_comuna varchar2(5) not null,
    sector varchar2(3) not null,
    clase varchar2(5) not null,
    valor1 number(15,4) not null,
    valor2 number(15,4),
    valor3 number(15,4),
    primary key (vers, cod_comuna, sector, clase)
);
