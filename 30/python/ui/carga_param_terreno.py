import reav_config
import busy_cursor
from carga_parametros import *
from win_carga_parametros_result import *

from bd import dao_param_terreno
from bd.bd_connection import get_connection

_DO_CARGA = True

def carga_datos_terreno_lineas():
    with get_connection() as connection, busy_cursor.BusyCursor():
        if _DO_CARGA:
            carga_param = CargaParametros(
                            connection,
                            'datos_terreno_linea',
                            titulo_archivo='datos de terreno (líneas)', 
                            sql_insert_archivo=dao_param_terreno.SQL_DATOS_TERRENO_LINEA_INSERT_ARCHIVO,
                            sql_post_insert_archivo=dao_param_terreno.SQL_DATOS_TERRENO_LINEA_UPDATE,
            )
            result = carga_param.procesa()
        else:
            # para ver estadisticas mientras omitimos SQL:
            result = ('datos_terreno_linea.txt', 18, 150)

        if result:
            '''
            win_carga_parametros_result(
                titulo='Datos de terreno (líneas)', 
                result=result, 
                tabla_param='av30_param_terreno.datos_terreno_linea', 
                nombre_param='datos_terreno_linea')
            '''

            win_carga_parametros_result(
                'Datos de terreno (líneas)', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_terreno.datos_terreno_linea', 
                    llave = ('rol', 'num_linea'),
                    valores = ('cod_ah', 'cod_excepcion', 'factor_excepcion', 'factor_guia_terreno'),
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias  = {'rol':                 'rol',
                        'num_linea':           'línea', 
                        'cod_ah':              'área homogénea',
                        'cod_excepcion':       'código caso excepcional',
                        'factor_excepcion':    'coeficiente caso excepcional',
                        'factor_guia_terreno': 'coeficiente guía terreno',
                        },
                format = {'num_linea': lambda n : '{:,}'.format(int(n)) if n else '',
                          'cod_excepcion': lambda n : '{:,}'.format(n) if n else '',
                          'factor_excepcion': lambda n : '{:,}'.format(float(n)) if n else '',
                          'factor_guia_terreno': lambda n : '{:,}'.format(float(n)) if n else '',
                        }
                )

        connection.commit()

def carga_datos_terreno_predios():
    with get_connection() as connection, busy_cursor.BusyCursor():
        if _DO_CARGA:
            carga_param = CargaParametros(
                            connection,
                            'datos_terreno_predio',
                            titulo_archivo='datos de terreno (predios)', 
                            tabla_stage='av30_stage.datos_terreno_predio',
                            sql_insert_archivo=dao_param_terreno.SQL_DATOS_TERRENO_PREDIO_INSERT_ARCHIVO,
                            sql_post_insert_archivo=dao_param_terreno.SQL_DATOS_TERRENO_PREDIO_INSERT_PARAM,
            )
            result = carga_param.procesa()
        else:
            # para ver estadisticas mientras omitimos SQL:
            result = ('datos_terreno_predio.txt', 17, 152)

        if result:
            win_carga_parametros_result(
                'Datos de terreno (predios)', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_terreno.datos_terreno_predio', 
                    llave = ('rol', ),
                    valores = ('cod_ah', 'cod_excepcion', 'factor_excepcion', 'factor_guia_terreno'),
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias  = {'rol':                 'rol',
                        'cod_ah':              'área homogénea',
                        'cod_excepcion':       'código caso excepcional',
                        'factor_excepcion':    'coeficiente caso excepcional',
                        'factor_guia_terreno': 'coeficiente guía terreno',
                        },
                )

        connection.commit()

def carga_factor_altura():
    with get_connection() as connection, busy_cursor.BusyCursor():
        carga_param = CargaParametros(
                        connection,
                        'factor_altura',
                        titulo_archivo='coeficientes de altura', 
                        sql_insert_archivo=dao_param_terreno.SQL_FACTOR_ALTURA_INSERT_ARCHIVO,
        )
        result = carga_param.procesa()
        # result = (46, 47)
        if result:
            win_carga_parametros_result(
                titulo='Coeficientes de altura', 
                result=result, 
                tabla_param='av30_param_terreno.factor_altura', 
                nombre_param='factor_altura')

        connection.commit()

def carga_factor_superficie():
    with get_connection() as connection, busy_cursor.BusyCursor():
        if _DO_CARGA:
            carga_param = CargaParametros(
                            connection,
                            'factor_superficie',
                            titulo_archivo='coeficientes de superficie', 
                            sql_insert_archivo=dao_param_terreno.SQL_FACTOR_SUPERFICIE_INSERT_ARCHIVO,
            )
            result = carga_param.procesa()
        else:
            # para ver estadisticas mientras omitimos SQL:
            # result = ('valores_terreno_prueba.csv', 194, 196)
            result = ('Factor_ajuste_24-07-2025.txt', 411, 416)

        if result:
            win_carga_parametros_result(
                'Registro de coeficientes de superficie', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_terreno.factor_superficie', 
                    llave = ('cod_comuna', 'cod_ah', 'superficie_desde'),
                    # valores = {'superficie_hasta': -1, 'factor': 1},
                    valores = ('superficie_hasta', 'factor'),
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias  = {'cod_comuna':       'comuna', 
                        'cod_ah':           'área homogénea',
                        'superficie_desde': 'inicio rango superficie',
                        'superficie_hasta': 'fin rango superficie',
                        'factor':           'coeficiente superficie',
                        },
                anchor = {'superficie_desde': tk.E,
                        'superficie_hasta': tk.E,
                        'factor':           tk.E,
                        },
                format = {'superficie_desde': lambda n : '{:,}'.format(int(n)) if n else '',
                        'superficie_hasta': lambda n : '{:,}'.format(int(n)) if n else '',
                        'factor':           lambda n : '{:,}'.format(float(n)) if n else '',
                        }
                )

        connection.commit()

def carga_valores_terreno():
    with get_connection() as connection, busy_cursor.BusyCursor():
        if _DO_CARGA:
            carga_param = CargaParametros(
                            connection,
                            'valor_terreno',
                            titulo_archivo='valores de terreno', 
                            sql_insert_archivo=dao_param_terreno.SQL_VALOR_TERRENO_INSERT_ARCHIVO,
                            moneda_montos=reav_config.moneda_valores_terreno,
            )
            result = carga_param.procesa()
        else:
            # para ver estadisticas mientras omitimos SQL:
            result = ('valores_terreno_prueba.csv', 115, 138)

        if result:
            win_carga_parametros_result(
                'Registro de valores unitarios de terreno', 
                result[0],
                ResultadoCargaParametros(
                    connection,
                    tabla_param = 'av30_param_terreno.valor_terreno', 
                    llave = ('cod_comuna', 'cod_ah'),
                    # valores = {'valor': 0},
                    valores = ('valor', 'superficie_minima', 'superficie_maxima'),
                    id_param_1 = result[1], 
                    id_param_2 = result[2]),
                alias = {'cod_comuna': 'comuna', 'cod_ah': 'área homogénea'},
                anchor = {'valor': tk.E, 
                          'superficie_minima': tk.E, 
                          'superficie_maxima': tk.E, 
                         },
                format = {'valor': lambda n : '{:,}'.format(int(n)) if n else '',
                          'superficie_minima': lambda n : '{:,}'.format(int(n)) if n else '',
                          'superficie_maxima': lambda n : '{:,}'.format(int(n)) if n else '',
                         })

        connection.commit()
