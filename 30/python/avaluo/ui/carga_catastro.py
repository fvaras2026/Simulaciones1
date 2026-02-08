from tkinter import filedialog

from bd import bd_connection
from . import busy_cursor
from . import carga_parametros
from .dao import dao_catastro 

def carga_catastro():
    filepath = filedialog.askdirectory(title='Seleccione carpeta catastro')
    print('cargando tablas stage de catastro desde ' + filepath + '...')
    print('cargando bienes comunes...')
    carga_catastro_bienes_comunes(filepath)
    print('cargando predios...')
    carga_catastro_predios(filepath)
    print('cargando líneas...')
    carga_catastro_lineas(filepath)    
    print('cargando cuotas...')
    carga_catastro_giro(filepath)    
    print('catastro cargado en stage')

    # TODO: obtener estos datos de un form!
    with bd_connection.get_connection() as connection:
        with (connection.cursor() as cursor, busy_cursor.BusyCursor()):
            print('cargando catastro en esquema av30_catastro...')
            cursor.callproc('avaluo30.cat_insert',          # procedimiento
                            ('19',                          # EAC
                             '2025-04-22 00:00:00',         # fecha catastro
                             20251,                         # moneda giro
                             20251,                         # moneda simulacion
                             'catastro no agrícola 22-abr-2025',    # nombre catastro
                            )
            ) 
            print('catastro cargado en esquema av30_catastro')

def carga_catastro_bienes_comunes(dir_catastro):
    carga_parametros.carga_archivo(carpeta=dir_catastro,
                                   archivo='BBRR_BIENES_COMUNES.csv',
                                   tabla_stage='av30_stage.bien_comun',
                                   sql=dao_catastro.SQL_CATASTRO_BBCC_INSERT_ARCHIVO)

def carga_catastro_predios(dir_catastro):
    carga_parametros.carga_archivo(carpeta=dir_catastro,
                                   archivo='BBRR_PREDIO_EAC.csv',
                                   tabla_stage='av30_stage.predio',
                                   sql=dao_catastro.SQL_CATASTRO_PREDIO_EAC_INSERT_ARCHIVO)

    carga_parametros.carga_archivo(carpeta=dir_catastro,
                                   archivo='BBRR_PREDIO_NACIONAL.csv',
                                   tabla_stage='av30_stage.predio_ext',
                                   sql=dao_catastro.SQL_CATASTRO_PREDIO_NACIONAL_INSERT_ARCHIVO)

def carga_catastro_lineas(dir_catastro):
    carga_parametros.carga_archivo(carpeta=dir_catastro,
                                   archivo='BBRR_MAESTRO_LINEAS.csv',
                                   tabla_stage='av30_stage.linea',
                                   sql=dao_catastro.SQL_CATASTRO_LINEA_INSERT_ARCHIVO)

def carga_catastro_giro(dir_catastro):
    carga_parametros.carga_archivo(carpeta=dir_catastro,
                                   archivo='BBRR_GIRO_SEMESTRAL.csv',
                                   tabla_stage='av30_stage.giro',
                                   sql=dao_catastro.SQL_CATASTRO_GIRO_INSERT_ARCHIVO)
