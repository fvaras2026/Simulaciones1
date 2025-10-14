set autocommit = 0;
set unique_checks = 0;
set foreign_key_checks = 0;

set global innodb_flush_log_at_trx_commit=2;
set global sync_binlog=0;

truncate table av30_stage.bien_comun;

alter table av30_stage.bien_comun drop index idx_stgbcm_rol;
alter table av30_stage.bien_comun drop index idx_stgbcm_rbc;

-- load data infile 'import/bienes_comunes.csv'
load data infile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/catastro/BBRR_BIENES_COMUNES.csv'
into table av30_stage.bien_comun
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

commit;

alter table av30_stage.bien_comun add index idx_stgbcm_rol(rol, eac);
alter table av30_stage.bien_comun add index idx_stgbcm_rbc(rol, rol_bc);
