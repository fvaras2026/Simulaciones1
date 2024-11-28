from carga_parametros import *
from win_carga_parametros_result import *

from bd import dao_param_giro
from bd.bd_connection import get_connection

_DO_CARGA = True

def carga_predios_sin_sobretasa():
    with get_connection() as connection:
        if _DO_CARGA:
            carga_param = CargaParametros(
                                connection,
                                'sin_sobretasa',
                                titulo_archivo='predios sin sobretasa', 
                                sql_insert_archivo=dao_param_giro.SQL_PREDIO_SIN_SOBRETASA_INSERT_ARCHIVO,
            )
            result = carga_param.procesa()

        else:
            # para ver estadisticas mientras omitimos SQL:
            result = ('predios_sin_sobretasa.csv', 222, 242)

        if result:
            win_carga_parametros_result(
                'Predios sin sobretasa', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_giro.sin_sobretasa', 
                    llave = ('rol', ),
                    valores = None,
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias  = {'rol': 'rol'},
                )

        connection.commit()
