use avaluo20_stage;

truncate table stg_contribucion;

-- load data infile 'import/giro.csv' 
load data infile 'import/catastro/BBRR_PRENAC_RC.csv'
into table stg_contribucion
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(cnt_comuna_actual,
 cnt_manzana_actual,
 cnt_predio_actual,
 cnt_eac_origen,
 @pago_contribucion,
 @roco_serie,
 cnt_reav1_neta,
 cnt_reav1_adic,
 cnt_reav1_sobretasa,
 cnt_reav1_st_0275,
 @roco_monto_aseo,
 cnt_reav_avl_total,
 cnt_reav_avl_exento,
 @roco_monto_cont_total_sin_aseo,
 @roco_monto_cont_total_con_aseo,
 cod_ubicacion,
 cod_destino,
 concepto,
 afecto,
 exento);

insert into avaluo20.log(texto) values('load_contribuciones_csv.sql: load into stg_contribucion realizado');
commit;
