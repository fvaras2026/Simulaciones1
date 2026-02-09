from bd import bd_connection
from . import busy_cursor
from .carga_parametros import *
from .dao import dao_param_giro
from .win_carga_parametros_result import *

_DO_CARGA = True

def carga_predios_sin_sobretasa():
    with bd_connection.get_connection() as connection, busy_cursor.BusyCursor():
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
            result = ('predios_sin_sobretasa.csv', 59, 254)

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

if __name__ == '__main__':
    with bd_connection.get_connection() as connection:
        r = ResultadoCargaParametros(
            connection,
            tabla_param = 'av30_param_giro.sin_sobretasa', 
            llave = ('rol', ),
            valores = None,
            id_param_1 = 59, 
            id_param_2 = 254)
        r.print_resumen()
