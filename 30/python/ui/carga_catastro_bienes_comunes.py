import carga_parametros

sql_insert_stage = r'''
load data infile '{archivo}' 
into table av30_stage.bien_comun
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    eac,
    cmn_cnp,
    mnz_cnp,
    prd_cnp,
    cmn_bc_cnp,
    mnz_bc_cnp,
    prd_bc_cnp,
    factor_prorrateo,
    @pos,
    @fecha_carga_dw,
    @periodo
)
set 
    pos = nullif(@pos, ''),
    fecha_carga_dw = str_to_date(@fecha_carga_dw,'%d%b%Y:%T.%f'),
    periodo = nullif(@periodo, '')
'''

def carga_catastro_bienes_comunes(dir_catastro):
    carga_parametros.carga_archivo(carpeta=dir_catastro,
                                   archivo='BBRR_BIENES_COMUNES.csv',
                                   tabla_stage='av30_stage.bien_comun',
                                   sql=sql_insert_stage)
