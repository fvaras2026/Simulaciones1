import carga_parametros
import reav_config
from win_carga_parametros_result import *

sql_insert_archivo = r'''
    load data infile '{archivo}'
    into table av30_param_construccion.valor_construccion
    character set utf8
    fields terminated by ';'
    lines terminated by '\n'
    ignore 1 rows 
    (
        @cod_clase,
        @calidad,
        @valor
    )
    set id_param  = {id_param},
        cod_clase = trim(@cod_clase),
        calidad   = cast(case when trim(@calidad) = '' then '0' else trim(@calidad) end as decimal(2,0)),
        valor     = nullif(trim(@valor), '')
    '''

def carga_valores_construccion():
    carga_param = carga_parametros.CargaParametros(
                                       'valor_construccion',
                                       titulo_archivo='valores de construcción', 
                                       sql_insert_archivo=sql_insert_archivo,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_carga_parametros_result(
            titulo='Valores de construcción', 
            result=result, 
            tabla_param='av30_param_construccion.valor_construccion', 
            nombre_param='valor_construccion')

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
