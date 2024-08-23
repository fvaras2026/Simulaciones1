import carga_parametros
from win_carga_parametros_result import *

from bd import dao_param_predio

def carga_predios_sne():
    carga_param = carga_parametros.CargaParametros(
                                       'sne',
                                       titulo_archivo='predios SNE', 
                                       sql_insert_archivo=dao_param_predio.SQL_PREDIO_SNE_INSERT_ARCHIVO,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_carga_parametros_result(
            titulo='Predios SNE', 
            result=result, 
            tabla_param='av30_param_predio.sne', 
            nombre_param='sne')

def carga_ubicacion():
    carga_param = carga_parametros.CargaParametros(
                                       'ubicacion',
                                       titulo_archivo='ubicación', 
                                       sql_insert_archivo=dao_param_predio.SQL_UBICACION_INSERT_ARCHIVO,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_carga_parametros_result(
            titulo='Ubicación', 
            result=result, 
            tabla_param='av30_param_predio.ubicacion', 
            nombre_param='ubicacion')
