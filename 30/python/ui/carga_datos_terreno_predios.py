import carga_parametros
from win_carga_parametros_result import *

sql_insert_stage = r'''
    load data infile '{archivo}' 
    into table av30_stage.datos_terreno_predio
    character set utf8
    fields terminated by '|'
    lines terminated by '\n' 
    (
        @linea
    )
    set rol                 = substr(@linea, 1, 15),
        cod_ah              = substr(@linea, 16, 6),
        factor_guia_terreno = convert(substr(@linea, 22, 4), decimal(4)) / 100.0,
        factor_excepcion    = convert(substr(@linea, 26, 4), decimal(4)) / 100.0,
        cod_excepcion       = substr(@linea, 30, 2)
'''

# TODO: agregar join con av30_param_predio.predio_proceso
#       (pq archivo de datos, grande, puede incluir predios que no se usan)
sql_insert_param = r'''
    insert into av30_param_terreno.datos_terreno_predio (
           id_param,
           rol,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select %s,
           coalesce(rcc.rol_cnp, d.rol),
           d.cod_ah,
           d.cod_excepcion,
           d.factor_excepcion,
           d.factor_guia_terreno
      from av30_stage.datos_terreno_predio d
      left join av30_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = d.rol
'''

def carga_datos_terreno_predios():
    carga_param = carga_parametros.CargaParametros(
                                       'datos_terreno_predio',
                                       titulo_archivo='datos de terreno (predios)', 
                                       tabla_stage='av30_stage.datos_terreno_predio',
                                       sql_insert_archivo=sql_insert_stage,
                                       sql_post_insert_archivo=sql_insert_param,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_carga_parametros_result(
            titulo='Datos de terreno (predios)', 
            result=result, 
            tabla_param='av30_param_terreno.datos_terreno_predio', 
            nombre_param='datos_terreno_predio')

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
