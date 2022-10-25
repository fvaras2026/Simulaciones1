use avaluo20_stage;

truncate table stg_bien_comun;

-- load data infile 'import/bienes_comunes.csv'
load data infile 'import/catastro/BBRR_BIENES_COMUNES.csv'
into table stg_bien_comun
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(eac,
 cmn_cnp,
 mnz_cnp,
 prd_cnp,
 cmn_bc_cnp,
 mnz_bc_cnp,
 prd_bc_cnp,
 factor_prorrateo,
 @pos,
 @fecha_carga_dw,
 @periodo)
set 
 pos = nullif(@pos, ''),
 fecha_carga_dw = str_to_date(@fecha_carga_dw,'%d%b%Y:%T.%f'),
 periodo = nullif(@periodo, '')
 ;

insert into avaluo20.log(texto) values('load_lineas_csv.sql: load into stg_bien_comun realizado');
commit;
