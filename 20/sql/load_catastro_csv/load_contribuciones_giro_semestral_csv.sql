use avaluo20_stage;

truncate table stg_contribucion;

load data infile 'import/catastro/BBRR_GIRO_SEMESTRAL.csv'
into table stg_contribucion
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(cnt_comuna_actual,
 cnt_manzana_actual,
 cnt_predio_actual,
 @cnt_reav1_neta,
 @cnt_reav1_adic,
 @cnt_reav1_sobretasa,
 @cnt_reav1_st_0275,
 @aseo_sem)
set
 cnt_reav1_neta = case when @cnt_reav1_neta = '' then 0 else cast(@cnt_reav1_neta as decimal(20,0)) end,
 cnt_reav1_adic = case when @cnt_reav1_adic = '' then 0 else cast(@cnt_reav1_adic as decimal(20,0)) end,
 cnt_reav1_sobretasa = case when @cnt_reav1_sobretasa = '' then 0 else cast(@cnt_reav1_sobretasa as decimal(20,0)) end,
 cnt_reav1_st_0275 = case when @cnt_reav1_st_0275 = '' then 0 else cast(@cnt_reav1_st_0275 as decimal(20,0)) end;

insert into avaluo20.log(texto) values('load_contribuciones_csv.sql: load into stg_contribucion realizado');
commit;
