/* drop tables */

drop table if exists sim_contribucion cascade;
drop table if exists sim_linea cascade;
drop table if exists sim_participacion_bien_comun cascade;
drop table if exists sim_predio_compuesto cascade;
drop table if exists sim_predio cascade;
drop table if exists sim_res_comuna_ah_destino cascade;
drop table if exists sim_res_comuna_ah_ubicacion cascade;
drop table if exists sim_res_comuna_ah cascade;

drop table if exists beneficio_adulto_mayor cascade;
drop table if exists calidad_linea cascade;
drop table if exists comuna_grupo_comunal cascade;
drop table if exists condicion_linea_construccion cascade;
drop table if exists exencion_predio cascade;
drop table if exists factor_altura cascade;
drop table if exists factor_avaluo_global cascade;
drop table if exists factor_comercial cascade;
drop table if exists factor_frente_fondo cascade;
drop table if exists factor_predio_ah cascade;
drop table if exists factor_superficie cascade;
drop table if exists mapeo_clase_calidad cascade;
drop table if exists piso_comuna cascade;
drop table if exists sobretasa_predio cascade;
drop table if exists tasa_comuna cascade;

drop table if exists area_homogenea cascade;
drop table if exists calidad cascade;
drop table if exists clase cascade;
drop table if exists grupo_comunal cascade;
drop table if exists simulacion cascade;

drop table if exists linea cascade;
drop table if exists participacion_bien_comun cascade;
drop table if exists predio_compuesto cascade;
drop table if exists predio_eac cascade;
drop table if exists propiedad cascade;
drop table if exists predio cascade;
drop table if exists eac_base cascade;
drop table if exists eac cascade;

drop table if exists comuna cascade;
drop table if exists destino cascade;
drop table if exists exencion cascade;

drop table if exists log cascade;

/* create tables */

create table area_homogenea
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    nombre_ah varchar(100) not null,
    factor decimal(8,2) not null,
    superficie_maxima decimal(12,2) not null,
    valor_uf decimal(10,4) not null,
    primary key (id_simulacion, cod_comuna, cod_ah)
);

create table beneficio_adulto_mayor
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    contribucion_neta decimal(20,0) not null,
    contribucion_adicional decimal(20,0) not null,
    contribucion_sobretasa decimal(20,0) not null,
    primary key (id_simulacion, rol)
);

-- predios exentos de sobretasa
create table brsimsobretasa
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_simulacion, rol)
);

-- predios con sobretasa
create table brtmpnosne
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_simulacion, rol)
);

create table calidad
(
    id_simulacion mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    valor_uf decimal(10,4) not null,
    descripcion varchar(100) not null,
    primary key (id_simulacion, cod_clase, calidad)
);

create table calidad_linea
(
    id_simulacion mediumint not null default -1,
    -- TODO: revisar que cod_comuna, manzana tengan sentido, no parece
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),
    calidad decimal(2,0) not null,

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

create table caso_excepcional
(
    cod_excepcion varchar(5) not null,
    descripcion varchar(500) not null,
    factor decimal(4,2) not null,
    primary key (cod_excepcion)
);

create table clase
(
    id_simulacion mediumint not null default -1,
    cod_clase varchar(5) not null,
    tipo varchar(1) not null check (tipo in ('C','S')) comment 'C (construccion), S (suelo)',
    depreciacion decimal(8,4) not null,
    max_depreciacion decimal(8,4) not null,
    descripcion varchar(100) not null,
    primary key (id_simulacion, cod_clase)
);

create table comuna
(
    cod_comuna varchar(5) not null,
    nombre_comuna varchar(100) not null,
    cod_direccion_regional varchar(5) not null,
    primary key (cod_comuna)
);

create table comuna_grupo_comunal
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_grupo_comunal varchar(5) not null,
    primary key (id_simulacion, cod_comuna, cod_grupo_comunal)
);

create table condicion_linea_construccion
(
    -- eac varchar(10) not null,
    -- simulacion decimal(4,0) not null,
    cod_condicion varchar(5) not null,
    descripcion varchar(50),
    factor decimal(4,2) not null,
    primary key (/* eac, simulacion, */ cod_condicion)
);

create table datos_linea_terreno
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),

    cod_ah varchar(6),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

create table destino
(
    cod_destino varchar(5) not null,
    descripcion varchar(100) not null,
    primary key (cod_destino)
);

create table dfl2 -- BRTMPREBDFL2
(
    id_simulacion mediumint not null default -1,
    rol varchar(15),
    fraccion_dfl2 decimal(5,4),
    primary key (id_simulacion, rol)
);

create table direccion_regional
(
    cod_direccion_regional varchar(5) not null,
    nombre_direccion_regional varchar(100) not null,
    orden decimal(2),
    primary key (cod_direccion_regional)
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
    -- tasa_menor decimal(5,3) not null, -- se toma de simulacion (es_final=1)
    -- tasa_mayor decimal(5,3) not null, -- se toma de simulacion (es_final=1)
    ipc decimal(8,2) not null,
    factor_actualizacion decimal(7,6),
    primary key (eac, eac_base)
);

create table exencion
(
    cod_exencion varchar(5) not null,
    descripcion varchar(50) null,
    factor decimal(4,2) not null,
    primary key (cod_exencion)
);

create table exencion_predio
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    cod_exencion varchar(5) not null,
    factor_exencion decimal(4,2) not null,
    primary key (id_simulacion, rol, cod_exencion)
);

-- se alimenta de archivo BRSNECOEF
create table factor_ah
(
    id_simulacion mediumint not null default -1,
    cod_ah varchar(6) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, cod_ah)
);

create table factor_altura
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    piso_desde decimal(3,0) not null,
    piso_hasta decimal(3,0),
    factor decimal(5,2) not null,
    primary key (id_simulacion, cod_comuna, cod_ah, piso_desde)
);

create table factor_avaluo_global
(
    id_simulacion mediumint not null default -1,
    eac_origen varchar(10) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, eac_origen)
);

create table factor_comercial
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    manzana varchar(5),
    rol varchar(15),
    num_linea decimal(4,0),
    factor_guia decimal(5,2),
    factor_corrector decimal(5,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    _num_linea decimal(4,0) as (coalesce(num_linea, -1)),
    
    unique (id_simulacion, _cod_comuna, _manzana, _rol, _num_linea)
);

create table factor_frente_fondo
(
    id_simulacion mediumint not null default -1,
    inicio_cuo decimal(8,3) not null,
    fin_cuo decimal(8,3),
    factor decimal(5,2) not null,
    primary key (id_simulacion, inicio_cuo)
);

create table factor_predio_ah
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5),
    cod_ah varchar(6),
    manzana varchar(5),
    rol varchar(15),
    cod_excepcion varchar(5),
    factor_excepcion decimal(4,2),
    factor_guia_terreno decimal(4,2),

    -- columnas virtuales para definicion de indice unico
    _cod_comuna varchar(5) as (coalesce(cod_comuna, '_')),
    _cod_ah varchar(6) as (coalesce(cod_ah, '_')),
    _manzana varchar(5) as (coalesce(manzana, '_')),
    _rol varchar(15) as (coalesce(rol, '_')),
    
    unique (id_simulacion, _cod_comuna, _cod_ah, _manzana, _rol)
);

create table factor_superficie
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    superficie_desde decimal(9) not null,
    superficie_hasta decimal(9),
    factor decimal(5,2) not null,
    primary key (id_simulacion, cod_comuna, cod_ah, superficie_desde)
);

create table grupo_comunal
(
    id_simulacion mediumint not null default -1,
    cod_grupo_comunal varchar(5) not null,
    factor decimal(5,2) not null,
    primary key (id_simulacion, cod_grupo_comunal)
);

create table linea
(
    eac varchar(10) not null,
    rol varchar(15) not null,
    eac_base varchar(10) not null,
    tipo varchar(5) not null check (tipo in ('CO','TA','TN')) comment 'CO (construccion), TA (terreno agricola), TN (terreno no agricola)',
    num_linea decimal(4,0) not null,
    ano_construccion decimal(4,0),
    superficie decimal(11,2),
    frente decimal(8,2) comment 'frente en metros',
    fondo decimal(9,0),
    numero_piso decimal(3,0),
    cod_ah varchar(6),
    cod_destino varchar(5),
    cod_excepcion varchar(5) comment 'cod excepcion terreno',
    factor_excepcion decimal(5,2) default 1 comment 'factor excepcion terreno',
    factor_otros decimal(6,2) not null default 1,
    cod_clase varchar(5),
    calidad decimal(2,0),
    cod_condicion varchar(5),
    factor_condicion decimal(5,2) default 1,
    avaluo decimal(20),
    primary key (eac, rol, tipo, num_linea)
);

create table log
(
    id mediumint not null auto_increment,
    id_simulacion mediumint,
    fecha timestamp(6) not null default current_timestamp(6),
    texto varchar(1000),
    primary key (id)
);

create table mapeo_clase_calidad
(
    id_simulacion_origen mediumint not null,
    cod_clase_origen varchar(5) not null,
    calidad_origen decimal(2,0) not null,
    id_simulacion mediumint not null default -1,
    cod_clase varchar(5) not null,
    calidad decimal(2,0) not null,
    primary key (id_simulacion_origen, cod_clase_origen, calidad_origen, id_simulacion)
);

create table participacion_bien_comun
(
    eac varchar(10) not null,
    rol_predio varchar(15) not null,
    rol_bien_comun varchar(15) not null,
    factor_prorrateo decimal(8,6) not null,
    primary key (eac, rol_predio, rol_bien_comun)
);

create table piso_comuna
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    piso decimal(3,0) not null,
    primary key (id_simulacion, cod_comuna)
);

create table predio
(
    rol varchar(15) not null,
    cod_comuna varchar(5) not null,
    manzana varchar(5) not null,
    num_predio varchar(5) not null,
    direccion varchar(100),
    primary key (rol)
);

create table predio_compuesto
(
    eac varchar(10) not null,
    rol_predio varchar(15) not null,
    rol_parte varchar(15) not null,
    primary key (eac, rol_predio, rol_parte)
);

create table predio_eac
(
    eac varchar(10) not null,
    rol varchar(15) not null,
    eac_base varchar(10),
    tipo varchar(5) check (tipo is null or tipo in ('BC','CO','PA','PL','RI','RP')) comment 'BC (bien comun), CO (copropiedad: asociado a bienes comunes), RI (rol individual, sin subdivision), RP (rol padre: rol con subdivision logica), PA (parte de una subdivision logica), PL (pozo lastrero)',
    cod_destino varchar(5),
    cod_ubicacion varchar(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')) comment 'R (rural), U (urbana), E (extension urbana)',
    afecto decimal(1,0),
    superficie decimal(10,0),
    anulacion_sobretasa varchar(5),
    tipo_abandono varchar(5),
    inicio_sobretasa decimal(5,0),
    fin_sobretasa decimal(5,0),
    ano_vigencia_desde decimal(4,0),
    ano_vigencia_hasta decimal(4,0),
    piso_maximo decimal(3,0),
    cod_exencion1 varchar(5),
    ano_exencion1 decimal(4,0),
    cod_exencion2 varchar(5),
    ano_exencion2 decimal(4,0),
    avaluo_terreno decimal(20,0),
    avaluo_construccion decimal(20,0),
    -- TODO: renombrar a avaluo_total!
    avaluo_total_anterior decimal(20,0),
    -- TODO: renombrar a avaluo_exento!
    avaluo_exento_anterior decimal(20,0),
    avaluo_global decimal(20,0) not null default 0,
    primary key (eac, rol)
);

create table propiedad
(
    rol varchar(15) not null,
    rut varchar(15) not null,
    fecha_inicio datetime not null,
    fecha_fin datetime,
    participacion decimal(2,2) not null,
    primary key (rol, rut, fecha_inicio)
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
    eac varchar(10) not null,
    origen varchar(5) not null default 'A' check (origen in ('A','I')), -- Avaluaciones, Informatica
    simulacion decimal(4,0) not null default -1,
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
    avaluo_exento_hab_proyectado decimal(20,0) as (variacion_avaluo * avaluo_exento_hab_anterior),
    avaluo_cambio_tasa_proyectado decimal(20,0) as (variacion_avaluo * avaluo_cambio_tasa_anterior),
    avaluo_exento_hab_indicado decimal(20,0),
    avaluo_cambio_tasa_indicado decimal(20,0),
    avaluo_exento_hab decimal(20,0) as coalesce(avaluo_exento_hab_indicado, avaluo_exento_hab_proyectado),
    avaluo_cambio_tasa decimal(20,0) as coalesce(avaluo_cambio_tasa_indicado, avaluo_cambio_tasa_proyectado),
    primary key (id),
    unique (eac, origen, simulacion)
);

/*
create table sne
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_simulacion, rol)
);

create table sobretasa_predio
(
    id_simulacion mediumint not null default -1,
    rol varchar(15) not null,
    primary key (id_simulacion, rol)
);
*/

create table stg_bien_comun -- SIMPARBCM
(
    eac varchar(10),
    comuna varchar(5),
    manzana varchar(5),
    predio varchar(5),
    eac_bc varchar(10),
    comuna_bc varchar(5),
    manzana_bc varchar(5),
    predio_bc varchar(5),
    cnp varchar(15),
    pos varchar(1),
    factor_prorrateo decimal(8,6)
);

create table stg_contribucion -- BRMAECONTOT
(
    cnt_comuna_actual varchar(5),
    cnt_manzana_actual varchar(5),
    cnt_predio_actual varchar(5),
    cnt_pre_avl_total decimal(20,0),
    cnt_pre_avl_exento decimal(20,0),
    cnt_pre_avl_afecto decimal(20,0),
    cnt_pre_avl_exe_ajus decimal(20,0),
    cnt_reav_avl_total decimal(20,0),
    cnt_reav_avl_exento decimal(20,0),
    cnt_reav_avl_afecto decimal(20,0),
    cnt_pre_neta decimal(20,0),
    cnt_pre_adic decimal(20,0),
    cnt_pre_sobretasa decimal(20,0),
    cnt_pre_st_0275 decimal(20,0),
    cnt_pre_cuota_compara decimal(20,0),
    cnt_pre_cbase decimal(20,0),
    cnt_ind_cbase decimal(20,0),
    cnt_pre_tot_pago decimal(20,0),
    cnt_pre_concepto varchar(1),
    cnt_reav1_neta decimal(20,0),
    cnt_reav1_adic decimal(20,0),
    cnt_reav1_sobretasa decimal(20,0),
    cnt_reav1_tot_sinb decimal(20,0),
    cnt_reav1_tot_pago decimal(20,0),
    cnt_reav1_concepto varchar(1),
    cnt_reav2_neta decimal(20,0),
    cnt_reav2_adic decimal(20,0),
    cnt_reav2_sobretasa decimal(20,0),
    cnt_reav2_tot_sinb decimal(20,0),
    cnt_reav2_tot_pago decimal(20,0),
    cnt_reav2_concepto varchar(1),
    cnt_cod_dst varchar(1),
    cnt_cod_ubi varchar(1),
    cnt_ano_termex decimal(4,0),
    cnt_simu varchar(2),
    cnt_si_sne varchar(1),
    cnt_afec_cofcom varchar(1),
    cnt_si_dfl2 varchar(1),
    cnt_futuras varchar(1),
    cnt_area_homog varchar(6),
    cnt_asociado varchar(1),
    cnt_padre varchar(1),
    cnt_tipo_carta varchar(1),
    cnt_eac_origen varchar(2),
    cnt_ah_origen varchar(6),
    cnt_contrib_bam decimal(20,0),
    cnt_cod_exe_1 varchar(3),
    cnt_ano_term_cod_1 decimal(4,0),
    cnt_cod_exe_2 varchar(3),
    cnt_ano_term_cod_2 decimal(4,0),
    cnt_num_rut varchar(8),
    cnt_dv_rut varchar(1),
    cnt_comuna_cnp varchar(5),
    cnt_manzana_cnp varchar(5),
    cnt_predio_cnp varchar(5)
);

create table stg_linea -- BRMAELINPRE
(
    dec_cmn_cnp varchar(5),
    dec_mnz_cnp varchar(5),
    dec_prd_cnp varchar(5),
    dec_cod_eac varchar(2),
    dec_tipo_lin varchar(1),
    dec_nro decimal(4,0),
    dec_avaluo decimal(20,0),
    dec_cod_cls_cons varchar(2),
    dec_cod_cld_cons varchar(1),
    dec_ano_cons decimal(4),
    dec_sup_vol varchar(7),
    dec_nro_piso varchar(3),
    dec_cfc_gui_cmr decimal(6,2),
    dec_cfc_crr_cmr decimal(6,2),
    dec_cfc_otro decimal(6,2),
    dec_cfc_dep decimal(6,3),
    dec_cod_dst varchar(1),
    dec_cod_cnd_esp varchar(2),
    dec_cod_est_cons_agr varchar(1),
    des_sup decimal(11,2),
    des_tipo_lna_trr varchar(1),
    des_cod_sec_cmn_agr varchar(2),
    des_cod_tip_exn varchar(3),
    des_cod_suelo varchar(3),
    det_cfc_gui decimal(5,2),
    det_cfc_crr decimal(5,2),
    det_frn decimal(6,2),
    det_fondo varchar(9),
    det_ind_geo varchar(1),
    det_cfc_uso_exclu decimal(5,2),
    det_cod_ah varchar(6),
    det_aj_sup decimal(4,2),
    det_aj_ff decimal(4,2),
    det_aj_alt decimal(4,2),
    det_aj_fac_excep decimal(4,2),
    det_aj_cod_excep varchar(2)
);

create table stg_predio -- BRMAEPREEAC
(
    de_cmn_cnp varchar(5),
    de_mnz_cnp varchar(5),
    de_prd_cnp varchar(5),
    rol varchar(15) as (concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp)),
    de_cod_eac varchar(2),
    de_cod_dst varchar(1),
    de_cod_per_vgn_ini varchar(5),
    ano_vigencia_desde decimal(4) as (convert(substring(de_cod_per_vgn_ini, 1, 4), unsigned integer)),
    de_cod_per_vgn_fin varchar(5),
    ano_vigencia_hasta decimal(4) as (convert(substring(de_cod_per_vgn_fin, 1, 4), unsigned integer)),
    de_ubc varchar(1),
    de_mon_avl_tot decimal(20,0),
    de_mon_avl_exe decimal(20,0),
    de_tip_avl_exe varchar(1),
    de_mon_avl_ter decimal(20,0),
    de_mon_avl_con decimal(20,0),
    de_cod_exen_1 varchar(3),
    de_cod_exen_2 varchar(3),
    de_ano_ter_exen_1 decimal(4,0),
    de_ano_ter_exen_2 decimal(4,0),
    de_cod_grp_cmn_excep varchar(1),
    de_otro varchar(4),
    de_ind_es_bcm varchar(1),
    de_ind_tiene_bcm varchar(1),
    de_ind_prd_padre varchar(1),
    de_eac_padre varchar(2),
    de_rol_cnp_padre varchar(15),
    de_tot_unid_padre decimal(4,0),
    de_tot_unid_bc1 decimal(4,0),
    de_tot_unid_bc2 decimal(4,0),
    de_tip_anul_sobret varchar(1),
    de_mon_avl_glo decimal(20,0),
    de_mon_avl_glo_ant decimal(20,0),
    de_area_homogenea varchar(6),
    de_ind_abandono varchar(1),
    de_per_ini_stasa varchar(5),
    de_ia_per_term varchar(5),
    porc_exe_1 decimal(9,3),
    porc_exe_2 decimal(9,3),
    de_piso_max decimal(3,0),
    de_marca_mun varchar(3),
    de_sup_terreno decimal(12,2)
);

create table stg_sim_predio
(
    de_cmn_cnp varchar(5),
    de_mnz_cnp varchar(5),
    de_prd_cnp varchar(5),
    rol varchar(15) as (concat(de_cmn_cnp, de_mnz_cnp, de_prd_cnp)),
    de_cod_eac varchar(2),
    de_cod_dst varchar(1),
    de_cod_per_vgn_ini varchar(5),
    ano_vigencia_desde decimal(4) as (convert(substring(de_cod_per_vgn_ini, 1, 4), unsigned integer)),
    de_cod_per_vgn_fin varchar(5),
    ano_vigencia_hasta decimal(4) as (convert(substring(de_cod_per_vgn_fin, 1, 4), unsigned integer)),
    de_ubc varchar(1),
    de_mon_avl_tot decimal(20,0),
    de_mon_avl_exe decimal(20,0),
    de_tip_avl_exe varchar(1),
    de_mon_avl_ter decimal(20,0),
    de_mon_avl_con decimal(20,0),
    de_cod_exen_1 varchar(3),
    de_cod_exen_2 varchar(3),
    de_ano_ter_exen_1 decimal(4,0),
    de_ano_ter_exen_2 decimal(4,0),
    de_cod_grp_cmn_excep varchar(1),
    de_otro varchar(4),
    de_ind_es_bcm varchar(1),
    de_ind_tiene_bcm varchar(1),
    de_ind_prd_padre varchar(1),
    de_eac_padre varchar(2),
    de_rol_cnp_padre varchar(15),
    de_tot_unid_padre decimal(4,0),
    de_tot_unid_bc1 decimal(4,0),
    de_tot_unid_bc2 decimal(4,0),
    de_tip_anul_sobret varchar(1),
    de_mon_avl_glo decimal(20,0),
    de_mon_avl_glo_ant decimal(20,0),
    de_area_homogenea varchar(6),
    de_ind_abandono varchar(1),
    de_per_ini_stasa varchar(5),
    de_ia_per_term varchar(5),
    porc_exe_1 decimal(9,3),
    porc_exe_2 decimal(9,3),
    de_piso_max decimal(3,0),
    de_marca_mun varchar(3),
    de_sup_terreno decimal(12,2)
);

create table stg_sobretasa
(
    rol varchar(15) not null
);

create table tasa_comuna
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    tasa decimal(5,3) not null,
    primary key (id_simulacion, cod_comuna)
);

-- TODO: simplificar: cod_ubicacion debe estar en area_homogenea,
--       y esta tabla debe tener prefijo stg_
create table ubicacion_ah
(
    id_simulacion mediumint not null default -1,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    cod_ubicacion varchar(5) not null,
    primary key (id_simulacion, cod_comuna, cod_ah)
);

