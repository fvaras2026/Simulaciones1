import carga_parametros
import reav_config
from estadisticas_parametros import *
from win_resultados import *

_SQL_INSERT_ARCHIVO = r'''
load data infile '{archivo}'
into table av30_param_terreno.valor_terreno
character set utf8
fields terminated by ';' optionally enclosed by '"'
lines terminated by '\n'
ignore 1 rows 
(
    @cod_comuna,
    cod_ah,
    @valor,
    @superficie_minima,
    @superficie_maxima
)
set id_param   = {id_param},
    cod_comuna = lpad(@cod_comuna, 5, '0'),
    valor      = nullif(trim(@valor), '')
'''

def carga_valores_terreno():
    '''
    carga_param = carga_parametros.CargaParametros(
                                       'valor_terreno',
                                       titulo_archivo='valores de terreno', 
                                       sql_insert_archivo=_SQL_INSERT_ARCHIVO,
                                       moneda_montos=reav_config.moneda_valores_terreno,
    )
    result = carga_param.procesa()
    '''
    result = (56, 115)

    if result:
        win_main.tkprint('calculando estadísticas... ')
        win_resultados('Valores unitarios de terreno', 
                       EstadisticasParametros(tabla_param = 'av30_param_terreno.valor_terreno', 
                                              llave = ('cod_comuna', 'cod_ah'),
                                              valores = {'valor': 0},
                                              id_param_1 = result[0], 
                                              id_param_2 = result[1]))
        win_main.tkprintln('ok')
        
