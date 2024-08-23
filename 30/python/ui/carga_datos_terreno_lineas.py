import carga_parametros
from win_carga_parametros_result import *

sql_insert_archivo = r'''
    load data infile '{archivo}' 
    into table av30_param_terreno.datos_terreno_linea
    character set utf8
    fields terminated by '|'
    lines terminated by '\n' 
    (
        @linea
    )
    set id_param            = {id_param},
        rol                 = substr(@linea, 3, 15),
        num_linea           = convert(substr(@linea, 18, 4), decimal(4)),
        cod_ah              = substr(@linea, 22, 6),
        factor_guia_terreno = convert(substr(@linea, 28, 4), decimal(4)) / 100.0,
        factor_excepcion    = convert(substr(@linea, 32, 3), decimal(4)) / 100.0,
        cod_excepcion       = substr(@linea, 35, 2)
'''

sql_update_rol = r'''
    update av30_param_terreno.datos_terreno_linea d
      join av30_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = d.rol
       set d.rol = rcc.rol_cnp
     where d.id_param = %s
'''

def carga_datos_terreno_lineas():
    carga_param = carga_parametros.CargaParametros(
                                       'datos_terreno_linea',
                                       titulo_archivo='datos de terreno (líneas)', 
                                       sql_insert_archivo=sql_insert_archivo,
                                       sql_post_insert_archivo=sql_update_rol,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_carga_parametros_result(
            titulo='Datos de terreno (líneas)', 
            result=result, 
            tabla_param='av30_param_terreno.datos_terreno_linea', 
            nombre_param='datos_terreno_linea')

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
