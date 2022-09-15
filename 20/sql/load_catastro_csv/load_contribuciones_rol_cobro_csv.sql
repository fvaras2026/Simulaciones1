use avaluo20_stage;

truncate table stg_contribucion;

load data infile 'import/giro_rol_cobro.csv' 
into table stg_contribucion
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
 @rol,
 cnt_comuna_actual,
 cnt_manzana_actual,
 cnt_predio_actual,
 cnt_reav_avl_total,
 cnt_reav_avl_exento,
 cnt_cod_ubi,
 cnt_cod_dst,
 cnt_reav2_neta,
 cnt_reav2_adic,
 cnt_reav2_sobretasa,
 cnt_reav2_st_0275,
 cnt_reav2_tot_pago
);

insert into avaluo20.log(texto) values('load_contribuciones_rol_cobro_csv.sql: load into stg_contribucion realizado');
commit;
