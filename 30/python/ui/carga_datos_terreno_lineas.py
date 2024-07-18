import carga_parametros
from win_resultados import *

sql_insert_stage = r'''
    load data infile '{archivo}' 
    into table av30_stage.datos_terreno_linea
    character set utf8
    fields terminated by '|'
    lines terminated by '\n'
    (@linea)
    set 
     rol = substr(@linea, 3, 15),
     num_linea = convert(substr(@linea, 18, 4), decimal(4)),
     cod_ah = substr(@linea, 22, 6),
     factor_guia_terreno = convert(substr(@linea, 28, 4), decimal(4)) / 100.0,
     factor_excepcion = convert(substr(@linea, 32, 3), decimal(4)) / 100.0,
     cod_excepcion = substr(@linea, 35, 2)
    '''

sql_insert_param = r'''
    insert into av30_param_terreno.datos_terreno_linea (
           id_param,
           rol,
           num_linea,
           cod_ah,
           cod_excepcion,
           factor_excepcion,
           factor_guia_terreno)
    select %s,
           coalesce(rcc.rol_cnp, d.rol),
           d.num_linea,
           d.cod_ah,
           d.cod_excepcion,
           d.factor_excepcion,
           d.factor_guia_terreno
      from av30_stage.datos_terreno_linea d
      left join av30_general.rol_cambio_comuna rcc 
            on rcc.rol_actual = d.rol
    '''

def carga_datos_terreno_lineas():
    carga_param = carga_parametros.CargaParametros(
                                       'datos_terreno_linea',
                                       titulo_archivo='datos de terreno (líneas)', 
                                       tabla_stage='av30_stage.datos_terreno_linea',
                                       sql_insert_archivo=sql_insert_stage,
                                       sql_insert_param=sql_insert_param,
    )
    result = carga_param.procesa()
    # result = (46, 47)
    if result:
        win_resultados(titulo='Datos de terreno (líneas)', 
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
