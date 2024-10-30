create sequence avl_calculo.seq_calculo;

create table avl_calculo.calculo (
    id integer default avl_calculo.seq_calculo.nextval not null,
    id_proceso integer not null,
    simulacion number(5) not null,
    fecha_creacion date default sysdate not null,
    id_parametros integer not null,
    es_final number(1) default 0 not null,
    descripcion varchar2(100),
    -- resultados proceso
    avaluo_vigente number(20),
    avaluo_simulado number(20),
    monto_exencion_base number(20),
    monto_exencion_ext number(20),
    monto_tasa_baja_base number(20),
    monto_tasa_baja_ext number(20),
    -- columnas calculadas
    constraint calc_pk primary key (id),
    constraint calc_proc_fk foreign key (id_proceso) 
        references avl_proceso.proceso(id),
    constraint calc_parm_fk foreign key (id_parametros) 
        references avl_param.parametros(id)
);

grant references on avl_calculo.calculo to avl_catastro;

-- tablas de avaluo de lineas

create table avl_calculo.coeficiente_linea (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    tipo_linea varchar2(5) not null,
    linea number(4) not null,
    cod_coeficiente varchar2(5) not null,
    coeficiente number(6,3),
    constraint lcfc_pk primary key (id_calculo, rol_cnp, tipo_linea, linea, cod_coeficiente),
    constraint lcfc_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint lcfc_line_fk foreign key (rol_cnp, tipo_linea, linea) 
        references avl_catastro.linea(rol_cnp, tipo_linea, linea)
);

create table avl_calculo.linea_terreno (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    linea number(4) not null,
    -- coeficientes terreno
    coef_altura number(5,2),
    coef_area_homogenea number(5,2),
    coef_corrector_terreno number(5,2),
    coef_caso_excepcional number(5,2),
    coef_frente_fondo number(5,2),
    coef_guia_terreno number(5,2),
    coef_superficie number(5,2),
    coef_rebaja_camino number(5,2),
    -- valor
    valor_unitario number(20,4) not null,
    constraint lter_pk primary key (id_calculo, rol_cnp, linea),
    constraint lter_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint lter_pred_fk foreign key (rol_cnp)
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.linea_construccion (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    linea number(4) not null,
    -- coeficientes construccion
    coef_condicion_especial number(5,2),
    coef_corrector_comercial number(6,2),
    coef_depreciacion number(6,3),
    coef_guia_comercial number(6,2),
    coef_otros number(6,2),
    factor_comuna number(5,2),
    -- valor
    valor_unitario number(20,4) not null,
    constraint lcns_pk primary key (id_calculo, rol_cnp, linea),
    constraint lcns_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint lcns_pred_fk foreign key (rol_cnp)
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.linea (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    tipo_linea varchar2(1) not null,
    linea number(4) not null,
    superficie number(11,2) not null,
    -- avaluo
    valor_unitario number(10) not null,
    avaluo number(20) not null,
    constraint clin_pk primary key (id_calculo, rol_cnp, tipo_linea, linea),
    constraint clin_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint clin_pred_fk foreign key (rol_cnp)
        references avl_catastro.predio(rol_cnp)
);

alter table avl_calculo.linea add cod_comuna_cnp as (substr(rol_cnp, 1, 5));
alter table avl_calculo.linea add manzana_cnp as (substr(rol_cnp, 6, 5));
alter table avl_calculo.linea add predio_cnp as (substr(rol_cnp, 11, 5));
alter table avl_calculo.linea add tipo_construccion as (case when tipo_linea = 'C' then 1 else 0 end);
alter table avl_calculo.linea add tipo_terreno as (case when tipo_linea = 'T' then 1 else 0 end);

-- tablas de avaluo de predios

create table avl_calculo.avaluo_lineas (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_terreno number(20) not null,
    avaluo_construccion_casa_patronal number(20) not null,
    avaluo_construccion_general number(20) not null,
    constraint avln_pk primary key (id_calculo, rol_cnp),
    constraint avln_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint avln_pred_fk foreign key (rol_cnp)
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.avaluo_bienes_comunes (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    avaluo number(20) not null,
    constraint avbc_pk primary key (id_calculo, rol_cnp),
    constraint avbc_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint avbc_pred_fk foreign key (rol_cnp)
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.avaluo_hijos (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_terreno number(20) not null,
    avaluo_construccion number(20) not null,
    avaluo as (avaluo_terreno + avaluo_construccion),
    constraint avhj_pk primary key (id_calculo, rol_cnp),
    constraint avhj_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint avhj_pred_fk foreign key (rol_cnp)
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.avaluo_total (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_lineas_terreno number(20) not null,
    avaluo_lineas_construccion number(20) not null,
    avaluo_hijos_terreno number(20),
    avaluo_hijos_construccion number(20),
    avaluo_bienes_comunes number(20),
    factor_avaluo_global number(9,6),
    avaluo_global number(20),
    avaluo_hijos as (
        case when avaluo_hijos_terreno is null and avaluo_hijos_construccion is null
             then null
             else coalesce(avaluo_hijos_terreno, 0) + coalesce(avaluo_hijos_construccion, 0)
        end
    ),
    avaluo_terreno as (
        avaluo_lineas_terreno + coalesce(avaluo_hijos_terreno, 0)
    ),
    avaluo_construccion as (
        avaluo_lineas_construccion + coalesce(avaluo_hijos_construccion, 0)
    ),
    avaluo_total as (
           avaluo_lineas_terreno
           + avaluo_lineas_construccion
           + coalesce(avaluo_hijos_terreno, 0)
           + coalesce(avaluo_hijos_construccion, 0)
           + coalesce(avaluo_bienes_comunes, 0)
           + coalesce(avaluo_global, 0) * coalesce(factor_avaluo_global, 1)
    ),
    constraint avto_pk primary key (id_calculo, rol_cnp),
    constraint avto_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint avto_pred_fk foreign key (rol_cnp)
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.coeficiente_predio (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    cod_coeficiente varchar2(5) not null,
    coeficiente number(6,3),
    constraint pcfc_pk primary key (id_calculo, rol_cnp, cod_coeficiente),
    constraint pcfc_calc_fk foreign key (id_calculo) 
        references avl_calculo.calculo(id) on delete cascade,
    constraint pcfc_line_fk foreign key (rol_cnp) 
        references avl_catastro.predio(rol_cnp)
);

-- tablas de avaluo exento

create table avl_calculo.exencion_coeficiente (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    cod_exencion varchar2(5) not null,
    ano_exencion number(4),
    coef_exencion number(10,6) not null,
    avaluo_total number(20) not null,
    avaluo_exento as (round(coef_exencion * avaluo_total)),
    constraint exco_pk primary key (id_calculo, rol_cnp),
    constraint exco_calc_pk foreign key (id_calculo)
        references avl_calculo.calculo(id) on delete cascade,
    constraint exco_pred_pk foreign key (rol_cnp) 
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.exencion_destino (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    cod_destino varchar2(5) not null,
    avaluo_total number(20) not null,
    avaluo_exento number(20) not null,
    constraint exde_pk primary key (id_calculo, rol_cnp),
    constraint exde_calc_pk foreign key (id_calculo)
        references avl_calculo.calculo(id) on delete cascade,
    constraint exde_pred_pk foreign key (rol_cnp) 
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.exencion_hijos (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_total number(20) not null,
    avaluo_exento number(20) not null,
    constraint exhi_pk primary key (id_calculo, rol_cnp),
    constraint exhi_calc_pk foreign key (id_calculo)
        references avl_calculo.calculo(id) on delete cascade,
    constraint exhi_pred_pk foreign key (rol_cnp) 
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.exencion_plenos_derechos (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_total number(20) not null,
    avaluo_exento number(20) not null,
    constraint expd_pk primary key (id_calculo, rol_cnp),
    constraint expd_calc_pk foreign key (id_calculo)
        references avl_calculo.calculo(id) on delete cascade,
    constraint expd_pred_pk foreign key (rol_cnp) 
        references avl_catastro.predio(rol_cnp)
);

create table avl_calculo.avaluo_exento (
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    avaluo_total number(20) not null,
    exencion_comuna number(20),
    exencion_destino number(20),
    exencion_coeficiente number(20),
    exencion_hijos number(20),
    exencion_plenos_derechos number(20),
    avaluo_exento number(20) not null,
    tipo_exencion as (
        case avaluo_exento
             when exencion_comuna          then 'COMNA'
             when exencion_destino         then 'DESTN'
             when exencion_coeficiente     then 'COEFE'
             when exencion_hijos           then 'HIJOS'
             when exencion_plenos_derechos then 'PLEDE'
             else '_'
        end),
    constraint avex_pk primary key (id_calculo, rol_cnp),
    constraint avex_calc_pk foreign key (id_calculo)
        references avl_calculo.calculo(id) on delete cascade,
    constraint avex_pred_pk foreign key (rol_cnp) 
        references avl_catastro.predio(rol_cnp)
);

-- tablas de giro

create table avl_calculo.cuota_base (
    -- valores ajustados a la moneda de giro
    id_calculo integer not null,
    rol_cnp varchar2(15) not null,
    es_futuro decimal(1,0) not null,
    avaluo_anterior_moneda_eac decimal(20,0),
    avaluo_exento_anterior_moneda_eac decimal(20,0),
    avaluo_moneda_eac decimal(20,0) not null,
    avaluo_exento_moneda_eac decimal(20,0) not null,
    avaluo_anterior decimal(20,0),
    avaluo_exento_anterior decimal(20,0),
    cuota_comparacion decimal(20,0),
    cuota_base_calc decimal(20,0) not null,    
    avaluo decimal(20,0) not null,
    avaluo_exento decimal(20,0) not null,
    piso_avaluo_tasa1 decimal(20,0) not null,
    tasa1 decimal(5,3) not null,
    piso_avaluo_tasa2 decimal(20,0),
    tasa2 decimal(5,3),

    parte1 decimal(20,0) not null,
    parte2 decimal(20,0),

    cuota_base decimal(20,0) as (case when es_futuro = 0 then cuota_base_calc else 0 end),

    cuota_sag_calc decimal(20,0) as (
        round(
          (coalesce(tasa1 * parte1, 0) + coalesce(tasa2 * parte2, 0))
          * 0.01 -- las tasas son porcentuales
          * 0.5) -- para pasar de anual a semestral
        ),

    -- cuota_semestral llevada a par
    cuota_sag_semestral decimal(20,0) as (
        round(cuota_sag_calc / 2.0) * 2),

    cuota_sag_anual decimal(20,0) as (
        2 * cuota_sag_semestral),

    primary key (id_proceso, rol)
);

create table avl_calculo.cuota_semestral (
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
