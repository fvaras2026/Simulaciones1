-- drop tables

-- drop table if exists av30_muestras.muestra cascade;

-- create tables

create table av30_muestras.muestra_stg (
    id varchar(20) not null,
    eac varchar(5) not null,
    tipo varchar(20) not null,
    estado varchar(5) not null,
    serie varchar(20) not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    manzana varchar(5) not null,
    predio varchar(5) not null,
    ano varchar(4) not null,
    fecha varchar(20) not null,
    valor_unitario decimal(25,10) not null
    /*
    MUE_MUESTRA_ID,
    EACE_CODIGO,
    MUE_TIPO_MUESTRA,
    MUE_ESTADO,
    MUE_INICIO_VIGENCIA,
    MUE_FIN_VIGENCIA,
    MUE_ULTIMA_MODIF,
    MUE_SERIE,
    MUE_VALOR_UNITARIO,
    MUE_VALOR_UNIT_RECAL,
    MUE_EXISTE_BC,
    MUE_COMUNA,
    MUE_MANZANA,
    MUE_PREDIO,
    MUE_AH_CODIGO,
    MUE_ULT_EAC_APLIC,
    MUE_ANIO_MUESTRA,
    MUE_ROL_BC_VIGENTE,
    MUE_SECTOR,
    MUE_FACTOR_PRORRATEO,
    MUE_FACTOR_PRORRATEO_RECALC,
    MUE_SUP_INDIVIDUAL,
    MUE_SUMA_PRORRATEO,
    MUE_SUP_BC,
    MUE_COEF_GUIA_MANTENEDOR,
    MUE_COEF_GUIA_CATASTRO,
    MUE_CANT_LINEAS_TERRENO,
    MUE_COEF_CORRECTOR_SUPERFICIE,
    MUE_COEF_CORRECTOR_ALTURA,
    MUE_AJUSTE_EXCEPCIONAL,
    MUE_FACTOR_AJUSTE_EXCEPCIONAL,
    MUE_COEF_AJUSTE_DIST_TCAMINO,
    MUE_RANGO_MIN_SUP,
    MUE_RANGO_MAX_SUP,
    MUE_AJUSTE_IMP_COMUNAL,
    MUE_MONTO_TOTAL_MUESTRA_UF,
    MUE_NUMERO_PISOS,
    MUE_REL_MONTO_TOTAL_MUESTRA,
    MUE_VALOR_UNIT_TERRENO_HOMO,
    MUE_PROMEDIO_MUESTRAS,
    MUE_COEF_CORRECTOR_FTE_FONDO,
    MUE_VALOR_UNIT_TERRENO_HOMOREC,
    MUE_VALOR_TOTAL_HOMOLOG,
    MUE_NIVEL_DENSINFICACION,
    MUE_SUP_IND_PRO_CALCULADA,
    MUE_SUP_IND_PRO,
    MUE_ESTADO_PROP,
    MUE_JUSTIFICACION_ESTADO,
    MUE_IND_PRINCIPAL,
    MUE_FECHA_MUESTRA,
    MUE_CANT_LINEAS_TERRENO_PREDIO,
    MUE_AVALUO_CONST_UV_CAT,
    MUE_SUPERFICIE_UV_CAT,
    MUE_AVALUO_CONST_UV_RECAL,
    MUE_SUPERFICIE_UV_RECAL
    */
    );

alter table av30_muestras.muestra_stg add index idx_mss_ah(cod_comuna, cod_ah);

/*
create table av30_muestras.muestra (
    id varchar(20) not null,
    eac varchar(5) not null,
    tipo varchar(20) not null,
    serie varchar(20) not null,
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    manzana varchar(5) not null,
    predio varchar(5) not null,
    rol varchar(15) as (concat(cod_comuna, manzana, predio)),
    ano varchar(4) not null,
    fecha date not null,
    valor_unitario decimal(20,6) not null,
    -- por ahora agrego columna 'valor' para integrar reavaluo con muestras, pendiente integrar bien!
    valor decimal(20,6),
    primary key (id)
);

alter table av30_muestras.muestra add index idx_mst_cmn(cod_comuna);
alter table av30_muestras.muestra add index idx_mst_rol(rol);
alter table av30_muestras.muestra add index idx_mst_aho(cod_comuna, cod_ah);
*/

create table av30_muestras.muestra (
    rol varchar(15) not null,
    tipo_muestra varchar(5),
    valor decimal(20,6) not null,
    primary key (rol)
);

create table av30_muestras.destinos_predios (
    rol varchar(15) not null,
    rol_actual varchar(15) not null,
    eac varchar(5) not null,
    cod_destino varchar(1),
    primary key(rol)
);

alter table av30_muestras.destinos_predios add index idx_mst_dst(rol_actual);

create table av30_muestras.valor_terreno (
    cod_comuna varchar(5) not null,
    cod_ah varchar(6) not null,
    valor decimal(20,4) not null,
    primary key (cod_comuna, cod_ah)
);
