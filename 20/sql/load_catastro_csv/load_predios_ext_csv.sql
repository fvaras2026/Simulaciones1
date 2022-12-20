use avaluo20_stage;

truncate table stg_predio_ext;

-- Antes de cargar BBRR_PREDIO_NACIONAL.csv:
--   reemplazar ‘\’ por ‘ ‘. En vi: :%s/\\/ /g
--   eliminar acentos en letras acentuadas (mayusculas)
--   reemplazar eñes por enes
--   reemplazar acentos solos por comillas simples

-- load data infile 'import/predios.csv'
load data infile 'import/catastro/BBRR_PREDIO_NACIONAL.csv'
into table stg_predio_ext
-- character set utf8
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(cmn_cnp,
 mnz_cnp,
 prd_cnp,
 existencia,
 ano_vigencia,
 semestre_vigencia,
 @pnb_fojas_cbr,
 @pnb_numero_cbr,
 @pnb_agno_cbr,
 @pnb_fecha_cbr,
 @pnb_comu_codigo_postal,
 @pnb_cod_postal_postal,
 @pnb_cod_postal_predial,
 @pnb_direccion_postal,
 direccion,
 poblacion,
 rut_contribuyente,
 dv_contribuyente,
 rut_propietario,
 dv_propietario,
 nombre_propietario,
 @pnb_comuna_cnp_matriz,
 @pnb_manzana_cnp_matriz,
 @pnb_predio_cnp_matriz,
 comuna_actual,
 manzana_actual,
 predio_actual,
 ultimo_eac_aplicado,
 @pnb_pago_contribucion,
 @pnb_perm_edif_num,
 @pnb_perm_edif_fecha,
 @pnb_recep_num,
 @pnb_recep_fecha,
 @pnb_decre_term_num,
 @pnb_decre_term_fecha,
 @peri_agno_mes,
 @pnb_fecha_carga_dw);

insert into avaluo20.log(texto) values('load_predios_csv.sql: load into stg_predio_ext realizado');
commit;
