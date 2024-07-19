import carga_parametros
from win_resultados import *

sql_insert_archivo = r'''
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

def carga_factor_superficie():
    carga_param = carga_parametros.CargaParametros(
                                       'factor_superficie',
                                       titulo_archivo='coeficientes de superficie', 
                                       sql_insert_archivo=sql_insert_archivo,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_resultados(titulo='Coeficientes de superficie', 
                       result=result, 
                       tabla_param='av30_param_terreno.factor_superficie', 
                       nombre_param='factor_superficie')

# base para determinacion de diferencias
'''
select count(*)
  from av30_proceso.param_compuesto p0
  join av30_param_terreno.valor_terreno v0
        on v0.id_param = coalesce(p0.id_ref, p0.id)
  join av30_param_terreno.valor_terreno v1
        on v1.id_param = 47
       and v1.cod_comuna = v0.cod_comuna
       and v1.cod_ah = v0.cod_ah
       and v1.valor <> v0.valor
 where p0.id = 21;
'''
