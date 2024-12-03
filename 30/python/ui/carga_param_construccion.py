import busy_cursor
import carga_parametros
from win_carga_parametros_result import *

from bd import dao_param_construccion
from bd.bd_connection import get_connection

def carga_valores_construccion():
    with get_connection() as connection, busy_cursor.BusyCursor():
        carga_param = carga_parametros.CargaParametros(
                                        connection,
                                        'valor_construccion',
                                        titulo_archivo='valores de construcción', 
                                        sql_insert_archivo=dao_param_construccion.SQL_VALOR_CONSTRUCCION_INSERT_ARCHIVO,
        )
        result = carga_param.procesa()
        # result = (46, 47)
        if result:
            win_carga_parametros_result(
                titulo='Valores de construcción', 
                result=result, 
                tabla_param='av30_param_construccion.valor_construccion', 
                nombre_param='valor_construccion')

        connection.commit()
