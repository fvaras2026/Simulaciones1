truncate table av30_muestras.muestra
truncate table av30_muestras.muestra_stg

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/muestras.csv'
-- load data infile 'import/param/muestras.csv'
into table av30_muestras.muestra_stg
character set utf8
fields terminated by '|'
lines terminated by '\n'
(
    id,
    eac,
    tipo,
    estado,
    @MUE_INICIO_VIGENCIA,
    @MUE_FIN_VIGENCIA,
    @MUE_ULTIMA_MODIF,
    serie,
    valor_unitario,
    @MUE_VALOR_UNIT_RECAL,
    @MUE_EXISTE_BC,
    cod_comuna,
    manzana,
    predio,
    cod_ah,
    @MUE_ULT_EAC_APLIC,
    ano,
    @MUE_ROL_BC_VIGENTE,
    @MUE_SECTOR,
    @MUE_FACTOR_PRORRATEO,
    @MUE_FACTOR_PRORRATEO_RECALC,
    @MUE_SUP_INDIVIDUAL,
    @MUE_SUMA_PRORRATEO,
    @MUE_SUP_BC,
    @MUE_COEF_GUIA_MANTENEDOR,
    @MUE_COEF_GUIA_CATASTRO,
    @MUE_CANT_LINEAS_TERRENO,
    @MUE_COEF_CORRECTOR_SUPERFICIE,
    @MUE_COEF_CORRECTOR_ALTURA,
    @MUE_AJUSTE_EXCEPCIONAL,
    @MUE_FACTOR_AJUSTE_EXCEPCIONAL,
    @MUE_COEF_AJUSTE_DIST_TCAMINO,
    @MUE_RANGO_MIN_SUP,
    @MUE_RANGO_MAX_SUP,
    @MUE_AJUSTE_IMP_COMUNAL,
    @MUE_MONTO_TOTAL_MUESTRA_UF,
    @MUE_NUMERO_PISOS,
    @MUE_REL_MONTO_TOTAL_MUESTRA,
    @MUE_VALOR_UNIT_TERRENO_HOMO,
    @MUE_PROMEDIO_MUESTRAS,
    @MUE_COEF_CORRECTOR_FTE_FONDO,
    @MUE_VALOR_UNIT_TERRENO_HOMOREC,
    @MUE_VALOR_TOTAL_HOMOLOG,
    @MUE_NIVEL_DENSINFICACION,
    @MUE_SUP_IND_PRO_CALCULADA,
    @MUE_SUP_IND_PRO,
    @MUE_ESTADO_PROP,
    @MUE_JUSTIFICACION_ESTADO,
    @MUE_IND_PRINCIPAL,
    fecha,
    @MUE_CANT_LINEAS_TERRENO_PREDIO,
    @MUE_AVALUO_CONST_UV_CAT,
    @MUE_SUPERFICIE_UV_CAT,
    @MUE_AVALUO_CONST_UV_RECAL,
    @MUE_SUPERFICIE_UV_RECAL
);

insert into av30_muestras.muestra (
    id,
    eac,
    tipo,
    serie,
    cod_comuna,
    cod_ah,
    manzana,
    predio,
    ano,
    fecha,
    valor_unitario
)
select id,
       eac,
       tipo,
       serie,
       lpad(cod_comuna, 5, '0') cod_comuna,
       cod_ah,
       lpad(manzana, 5, '0') manzana,
       lpad(predio, 5, '0') predio,
       cast(ano as decimal(4)) ano,
       cast(fecha as date) fecha,
       valor_unitario
  from av30_muestras.muestra_stg
 where estado = 'A'
   and eac = '20'
   and tipo = '1';


-- COMUNA_CNP;MANZANA_CNP;PREDIO_CNP;COMUNA_ACTUAL;MANZANA_ACTUAL;PREDIO_ACTUAL;EAC;DESTINO
-- 3202;1;1;3202;1;1;14;H

load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/ROLES_EAC_DESTINO.csv'
into table av30_muestras.destinos_predios
character set utf8
fields terminated by ';'
lines terminated by '\n'
ignore 1 rows
(
    @comuna_cnp,
    @manzana_cnp,
    @predio_cnp,
    @comuna_actual,
    @manzana_actual,
    @predio_actual,
    eac,
    cod_destino
)
set rol        = concat(lpad(@comuna_cnp, 5, '0'),
                        lpad(@manzana_cnp, 5, '0'),
                        lpad(@predio_cnp, 5, '0')),
    rol_actual = concat(lpad(@comuna_actual, 5, '0'),
                        lpad(@manzana_actual, 5, '0'),
                        lpad(@predio_actual, 5, '0'));


load data infile 'E:/Reavaluo_SNE_2023/REAV_AGRICOLA_2024/data/ah_2024.csv'
into table av30_muestras.valor_terreno
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    valor,
    cod_comuna,
    cod_ah,
    @dum01,
    @dum02,
    @dum03,
    @dum04,
    @dum05,
    @dum06,
    @dum07,
    @dum08,
    @dum09,
    @dum10,
    @dum11,
    @dum12,
    @dum13,
    @dum14
 );

update av30_muestras.valor_terreno 
   set cod_comuna = concat('0', cod_comuna)
 where length(cod_comuna) < 5;
