from bd import bd_connection
from . import busy_cursor
from .carga_parametros import *
from .dao import dao_param_predio
from .win_carga_parametros_result import *

_DO_CARGA = True

def carga_predios_sne():
    with bd_connection.get_connection() as connection, busy_cursor.BusyCursor():
        carga_param = CargaParametros(
                            connection,
                            'sne',
                            titulo_archivo='predios SNE', 
                            sql_insert_archivo=dao_param_predio.SQL_PREDIO_SNE_INSERT_ARCHIVO,
        )
        result = carga_param.procesa()
        # result = (46, 47)
        if result:
            '''
            win_carga_parametros_result(
                titulo='Predios SNE', 
                result=result, 
                tabla_param='av30_param_predio.sne', 
                nombre_param='sne')
            '''
            win_carga_parametros_result(
                'Predios SNE', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_predio.sne', 
                    llave = ('rol', ),
                    valores = None,
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias  = {'rol': 'rol'},
                )

        connection.commit()

def carga_predios_descartados():
    with bd_connection.get_connection() as connection, busy_cursor.BusyCursor():
        if _DO_CARGA:
            carga_param = CargaParametros(
                                connection,
                                'sne',
                                titulo_archivo='predios descartados', 
                                tabla_stage='av30_stage.predio_descartado',
                                sql_insert_archivo=dao_param_predio.SQL_PREDIO_DESCARTADO_INSERT_ARCHIVO,
                                sql_post_insert_archivo=dao_param_predio.SQL_PREDIO_DESCARTADO_INSERT_PARAM,
            )
            result = carga_param.procesa()

        else:
            # para ver estadisticas mientras omitimos SQL:
            result = ('predios_descartados.csv', 222, 242)

        if result:
            win_carga_parametros_result(
                'Predios descartados', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_predio.sne', 
                    llave = ('rol', ),
                    valores = None,
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias  = {'rol': 'rol'},
                )

        connection.commit()
    
def carga_ubicacion():
    with bd_connection.get_connection() as connection, busy_cursor.BusyCursor():
        carga_param = CargaParametros(
                            connection,
                            'ubicacion',
                            titulo_archivo='ubicación', 
                            sql_insert_archivo=dao_param_predio.SQL_UBICACION_INSERT_ARCHIVO,
        )
        result = carga_param.procesa()
        if result:
            win_carga_parametros_result(
                'Ubicación', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_predio.ubicacion', 
                    llave = ('rol', ),
                    valores = ('cod_ubicacion', ),
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias  = {'rol': 'rol'},
                )

        connection.commit()
