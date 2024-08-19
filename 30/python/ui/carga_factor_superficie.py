import carga_parametros
from estadisticas_parametros import *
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
    '''
    carga_param = carga_parametros.CargaParametros(
                                       'factor_superficie',
                                       titulo_archivo='coeficientes de superficie', 
                                       sql_insert_archivo=_SQL_INSERT_ARCHIVO_CSV,
    )
    result = carga_param.procesa()
    '''
    result = ('E:factor_superficie.csv', 55, 114)
    if result:
        win_main.tkprint('calculando estadísticas... ')
        win_resultados('Registro de coeficientes de superficie', 
                       result[0],
                       EstadisticasParametros(tabla_param = 'av30_param_terreno.factor_superficie', 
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
        win_main.tkprintln('ok')

'''
exportacion cambios en factor superficie, llave
select 'comuna',
       'area_homogenea',
       'inicio_rango_anterior',
       'inicio_rango_nuevo',
       'factor'
 union all
select * from (
select t1.cod_comuna,
       t1.cod_ah,
       t1.superficie_desde inicio_rango_anterior,
       t2.superficie_desde inicio_rango_nuevo,
       t2.factor
  from 
(
        select (@row_number:=@row_number + 1) AS row_num,
               v1.cod_comuna,
               v1.cod_ah,
               v1.superficie_desde,
               v1.superficie_hasta,
               v1.factor
          from av30_proceso.param_compuesto p1
          join av30_proceso.param_compuesto p2
                on p2.id = 114
          join av30_param_terreno.factor_superficie v1
                on v1.id_param = coalesce(p1.id_ref, p1.id)
          left join av30_param_terreno.factor_superficie v2
                on v2.id_param = coalesce(p2.id_ref, p2.id)
               and v1.cod_comuna = v2.cod_comuna and v1.cod_ah = v2.cod_ah and v1.superficie_desde = v2.superficie_desde 
         where p1.id = 55
           and v2.id_param is null
         order by 1, 2, 3
) t1
  join 
(
        select (@row_number2:=@row_number2 + 1) AS row_num,
               v1.cod_comuna,
               v1.cod_ah,
               v1.superficie_desde,
               v1.superficie_hasta,
               v1.factor
          from av30_proceso.param_compuesto p1
          join av30_proceso.param_compuesto p2
                on p2.id = 55
          join av30_param_terreno.factor_superficie v1
                on v1.id_param = coalesce(p1.id_ref, p1.id)
          left join av30_param_terreno.factor_superficie v2
                on v2.id_param = coalesce(p2.id_ref, p2.id)
               and v1.cod_comuna = v2.cod_comuna and v1.cod_ah = v2.cod_ah and v1.superficie_desde = v2.superficie_desde 
         where p1.id = 114
           and v2.id_param is null
         order by 1, 2, 3
) t2 on t2.row_num = t1.row_num
 order by t1.row_num) t
  into outfile 'E:/Reavaluo_SNE_2023/REAV_SNE_2025/param/dif_factor_superficie.csv' 
fields terminated by ';' 
 lines terminated by '\n';
'''