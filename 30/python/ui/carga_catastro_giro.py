import carga_parametros

sql_insert_stage = r'''
load data infile '{archivo}' 
into table av30_stage.giro
character set latin1
fields terminated by '|' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows
(
    comuna_actual,
    manzana_actual,
    predio_actual,
    @neta_sem,
    @adicional_sem,
    @sobretasa_sem,
    @sobret_0275_sem,
    @aseo_sem
)
set neta_sem = nullif(@neta_sem, 0),
    adicional_sem = nullif(@adicional_sem, 0),
    sobretasa_sem = nullif(@sobretasa_sem, 0),
    sobret_0275_sem = nullif(@sobret_0275_sem, 0),
    aseo_sem = nullif(@aseo_sem, 0)
'''

def carga_catastro_giro(dir_catastro):
    carga_parametros.carga_archivo(carpeta=dir_catastro,
                                   archivo='BBRR_GIRO_SEMESTRAL.csv',
                                   tabla_stage='av30_stage.giro',
                                   sql=sql_insert_stage)
