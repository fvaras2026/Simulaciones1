from bd import bd_connection
from . import busy_cursor
from .carga_parametros import *
from .dao import dao_param_construccion
from .win_carga_parametros_result import *

def carga_factor_construccion_altura():
    with bd_connection.get_connection() as connection, busy_cursor.BusyCursor():
        carga_param = CargaParametros(
                          connection,
                          'factor_construccion_altura',
                          titulo_archivo='coeficientes de construcción en altura', 
                          sql_insert_archivo=dao_param_construccion.SQL_FACTOR_CONSTRUCCION_ALTURA_INSERT_ARCHIVO,
        )
        result = carga_param.procesa()
        # result = (46, 47)
        if result:
            win_carga_parametros_result(
                'Registro de coeficientes de construcción en altura', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_construccion.factor_construccion_altura', 
                    llave = ('cod_clase', 'calidad', 'piso_desde'),
                    valores = ('piso_hasta', 'factor'),
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias = {'cod_clase': 'clase', 
                         'calidad': 'calidad', 
                         'piso_desde': 'piso desde',
                         'piso_hasta': 'piso hasta',
                         'factor': 'coef',
                        },
                anchor = {'piso_hasta': tk.E, 'factor': tk.E},
                format = {'piso_hasta': lambda n : '{:,}'.format(int(n)) if n else '',
                          'factor': lambda n : '{:,}'.format(float(n)) if n else '',
                })

        connection.commit()

def carga_sin_coef_altura():
    with bd_connection.get_connection() as connection, busy_cursor.BusyCursor():
        carga_param = CargaParametros(
                          connection,
                          'sin_coef_altura',
                          titulo_archivo='predios sin coeficiente de construcción en altura', 
                          sql_insert_archivo=dao_param_construccion.SQL_SIN_COEF_ALTURA_INSERT_ARCHIVO,
        )
        result = carga_param.procesa()
        # result = (46, 47)
        if result:
            win_carga_parametros_result(
                'Registro de predios sin coeficiente de construcción en altura', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_construccion.sin_coef_altura', 
                    llave = ('rol',),
                    valores = None,
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias = {'rol': 'rol'},
                # anchor = {'rol': tk.E, 'rol': tk.E},
                # format = {}
                )

        connection.commit()

def carga_valores_construccion():
    with bd_connection.get_connection() as connection, busy_cursor.BusyCursor():
        carga_param = CargaParametros(
                          connection,
                          'valor_construccion',
                          titulo_archivo='valores de construcción', 
                          sql_insert_archivo=dao_param_construccion.SQL_VALOR_CONSTRUCCION_INSERT_ARCHIVO,
        )
        result = carga_param.procesa()
        # result = (46, 47)
        if result:
            '''
            win_carga_parametros_result(
                titulo='Valores de construcción', 
                result=result, 
                tabla_param='av30_param_construccion.valor_construccion', 
                nombre_param='valor_construccion')
            '''

            win_carga_parametros_result(
                'Registro de valores unitarios de construcción', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_construccion.valor_construccion', 
                    llave = ('cod_clase', 'calidad'),
                    # valores = {'valor': 0},
                    valores = ('valor', ),
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias = {'cod_clase': 'clase', 'calidad': 'calidad'},
                anchor = {'valor': tk.E},
                format = {'valor': lambda n : '{:,}'.format(int(n)) if n else ''})

        connection.commit()
