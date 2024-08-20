import carga_parametros
from carga_parametros_result import *
from win_resultados import *

_SQL_INSERT_ARCHIVO_TXT = r'''
load data infile '{archivo}' 
into table av30_param_terreno.factor_superficie
character set utf8
fields terminated by '|'
lines terminated by '\n' 
(
    @linea
)
set id_param         = {id_param},
    cod_comuna       = substr(@linea, 1, 5),
    cod_ah           = substr(@linea, 6, 6),
    superficie_desde = convert(substr(@linea, 12, 9), decimal(9)),
    superficie_hasta = convert(substr(@linea, 21, 9), decimal(9)),
    factor           = convert(substr(@linea, 30, 4), decimal(4)) / 100.0
'''

_SQL_INSERT_ARCHIVO_CSV = r'''
load data infile '{archivo}' 
into table av30_param_terreno.factor_superficie
character set utf8
fields terminated by ';'
lines terminated by '\n' 
ignore 1 rows
(
    @cod_comuna,
    cod_ah,
    @superficie_desde,
    @superficie_hasta,
    @factor
)
set id_param         = {id_param},
    cod_comuna       = lpad(@cod_comuna, 5, '0'),
    superficie_desde = convert(@superficie_desde, decimal(9)),
    superficie_hasta = convert(nullif(trim(@superficie_hasta), ''), decimal(9)),
    factor           = convert(@factor, decimal(5,2))
'''

def carga_factor_superficie():
    carga_param = carga_parametros.CargaParametros(
                                       'factor_superficie',
                                       titulo_archivo='coeficientes de superficie', 
                                       sql_insert_archivo=_SQL_INSERT_ARCHIVO_CSV,
    )
    result = carga_param.procesa()

    # para ver estadisticas mientras omitimos SQL:
    # result = (result[0], ) + (55, 114)

    if result:
        win_resultados('Registro de coeficientes de superficie', 
                       result[0],
                       ResultadoCargaParametros(tabla_param = 'av30_param_terreno.factor_superficie', 
                                                llave = ('cod_comuna', 'cod_ah', 'superficie_desde'),
                                                valores = {'superficie_hasta': -1, 'factor': 1},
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
                       format = {'superficie_desde': lambda n : '{:,}'.format(int(n)),
                                 'superficie_hasta': lambda n : '{:,}'.format(int(n)),
                                 'factor':           lambda n : '{:,}'.format(int(n)),
                                }
                      )
