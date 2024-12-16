create table avl_param.exencion_predios (
    codigo varchar2(5) not null,
    nombre varchar2(50) null,
    coeficiente number(4,2) not null,
    exencion_dfl2 number(1) not null, 
    constraint expr_pk primary key (codigo)
);

grant select on avl_param.exencion_predios to avl_calculo;

create table avl_param.factor_avaluo_global (
    id_param integer not null,
    eac_base number(4) not null,
    factor number(9,6) not null,
    constraint favg_pk primary key (id_param, eac_base),
    constraint favg_parm_fk foreign key (id_param) references avl_param.param_compuesto(id)
);

grant select on avl_param.factor_avaluo_global to avl_calculo;

create sequence avl_param.seq_parametros;

create table avl_param.parametros (
    id integer default avl_param.seq_parametros.nextval not null,
    id_reavaluo integer not null,
    fecha_creacion date default sysdate not null,
    fecha_desde date not null,
    fecha_hasta date, 
    activo number(1) default 1 not null,
    descripcion varchar2(100),
    es_simulacion0 number(1) default 0 not null,
    factor_terreno number(5,2) default 1 not null,
    factor_construccion number(5,2) default 1 not null,
    moneda_operacion number(5) not null,         -- moneda para el calculo de giro (avaluo en moneda EAC)
                                                 -- semestre de la moneda a utilizar: 20231, ...
    -- montos en moneda EAC (revisar si tiene sentido indicar monedas para cada monto)
    beneficio_casa_patronal number(20),
    monto_exencion number(20),                   -- si null, se calcula monto de exencion con regla de crecimiento proporcional con avaluo
    monto_exencion_plenos_derechos number(20),
    -- parametros para calculo de giro
    tasa number(5,3) not null,
    tasa_baja number(5,3),                       -- tasa baja para destino habitacional
    -- montos en moneda simulacion (revisar si tiene sentido)
    monto_cambio_tasa number(20),                -- si null, se calcula monto de tasa baja con regla de crecimiento proporcional con avaluo (TODO: revisar!)
    cuota_base_minima number(8) not null,
    cuota_vigente_minima number(8),
    -- referencias a parametros compuestos
    id_param_bam integer,
    id_param_coef_altura integer,
    id_param_coef_distancia_camino integer,
    id_param_coef_depreciacion integer,
    id_param_coef_superficie integer,
    id_param_comuna_exenta integer,
    id_param_datos_terreno_linea integer,
    id_param_datos_terreno_predio integer,
    id_param_factor_avaluo_global integer,
    id_param_factor_construccion integer,
    id_param_valor_construccion integer,
    id_param_valor_suelo integer,
    id_param_valor_terreno integer,
    id_param_predio_confirmado integer,
    id_param_predio_sin_sobretasa integer,
    id_param_tasa integer,
    id_param_ubicacion integer,
    constraint parm_pk primary key (id),
    constraint parm_reav_fk foreign key (id_reavaluo) references avl_eac.reavaluo(id),
    constraint parm_calt_fk foreign key (id_param_coef_altura) references avl_param.param_compuesto(id),
    constraint parm_cdcm_fk foreign key (id_param_coef_distancia_camino) references avl_param.param_compuesto(id),
    constraint parm_cdep_fk foreign key (id_param_coef_depreciacion) references avl_param.param_compuesto(id),
    constraint parm_csup_fk foreign key (id_param_coef_superficie) references avl_param.param_compuesto(id),
    constraint parm_cmex_fk foreign key (id_param_comuna_exenta) references avl_param.param_compuesto(id),
    constraint parm_dtln_fk foreign key (id_param_datos_terreno_linea) references avl_param.param_compuesto(id),
    constraint parm_dtpr_fk foreign key (id_param_datos_terreno_predio) references avl_param.param_compuesto(id),
    constraint parm_fagl_fk foreign key (id_param_factor_avaluo_global) references avl_param.param_compuesto(id),
    constraint parm_fcns_fk foreign key (id_param_factor_construccion) references avl_param.param_compuesto(id),
    constraint parm_fvco_fk foreign key (id_param_valor_construccion) references avl_param.param_compuesto(id),
    constraint parm_fvsu_fk foreign key (id_param_valor_suelo) references avl_param.param_compuesto(id),
    constraint parm_fvte_fk foreign key (id_param_valor_terreno) references avl_param.param_compuesto(id),
    constraint parm_prco_fk foreign key (id_param_predio_confirmado) references avl_param.param_compuesto(id),
    constraint parm_prss_fk foreign key (id_param_predio_sin_sobretasa) references avl_param.param_compuesto(id),
    constraint parm_tasa_fk foreign key (id_param_tasa) references avl_param.param_compuesto(id),
    constraint parm_ubic_fk foreign key (id_param_ubicacion) references avl_param.param_compuesto(id)
);

grant references, select on avl_param.parametros to avl_calculo;

create sequence avl_param.seq_param_compuesto;

create table avl_param.param_compuesto (
    id integer default avl_param.seq_param_compuesto.nextval not null,
    nombre varchar2(50) not null,
    fecha_creacion date default sysdate not null,
    id_reavaluo integer not null,
    id_ref integer,
    activo number(1) default 1 not null,
    descripcion varchar2(100),
    -- informacion particular para ciertos parametros
    tipo_moneda_montos varchar2(5), -- '$', 'UF', o algun otro, por el momento solo soportamos '$'
    moneda_montos number(5),    -- semestre moneda, si tipo_moneda_montos = '$'
    constraint pcmp_pk primary key (id),
    constraint fk_pcmp_pcmp foreign key (id_ref) references avl_param.param_compuesto(id)
);

grant select on avl_param.param_compuesto to avl_calculo;
grant references, select on avl_param.param_compuesto to avl_param_construccion;
grant references, select on avl_param.param_compuesto to avl_proceso;

create table avl_param.predio (
    id_param integer not null,
    rol_cnp varchar2(15) not null,
    constraint prpr_pk primary key (id_param, rol_cnp),
    constraint prpr_pcmp_fk foreign key (id_param)
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param.predio to avl_calculo;
grant select on avl_param.predio to avl_proceso;

create table avl_param.bam (
    id_param integer not null,
    rol_cnp varchar2(15) not null,
    cuota_neta number(20) not null,
    sobretasa_100 number(20) not null,
    sobretasa_025 number(20) not null,
    constraint pbam_pk primary key (id_param, rol_cnp),
    constraint pbam_pcmp_fk foreign key (id_param)
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param.bam to avl_calculo;

create table avl_param.ubicacion (
    id_param integer not null,
    rol_cnp varchar2(15) not null,
    cod_ubicacion varchar2(5) check (cod_ubicacion is null or cod_ubicacion in ('E','R','U')),
    constraint prub_pk primary key (id_param, rol_cnp),
    constraint prub_pcmp_fk foreign key (id_param)
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param.ubicacion to avl_calculo;

create table avl_param.comuna_exenta (
    id_param integer not null,
    cod_comuna varchar2(5) not null,
    constraint coex_pk primary key (id_param, cod_comuna),
    constraint coex_pcmp_fk foreign key (id_param)
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param.comuna_exenta to avl_calculo;

create table avl_param.tasa (
    id_param integer not null,
    cod_destino varchar2(5) not null,
    avaluo_desde number(20) not null,
    avaluo_hasta number(20),
    tasa number(5,3) not null,
    constraint tasa_pk primary key (id_param, cod_destino, avaluo_desde),
    constraint tasa_pcmp_fk foreign key (id_param)
        references avl_param.param_compuesto(id) on delete cascade
);

grant select on avl_param.tasa to avl_calculo;