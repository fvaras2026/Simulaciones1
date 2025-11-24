import functools
from tabulate import tabulate

from . import sql_coeficientes
from . import sql_param_proceso
from . import sql_procesos
from . import sql_tareas
from bd import bd_connection

_EAC = '19'

_COLUMNAS_PARAM_PROCESO = ['ano_depreciacion',
                           'ano_proceso',
                           'calcula_factor_frente_fondo',
                           'eac',
                           'es_simulacion0',
                           'exponente_calculo_coef_superficie',
                           'factor_construccion',
                           'factor_terreno',
                           'moneda_simulacion',
                           'monto_exencion',
                           'usa_condicion_especial_construccion',
                           'usa_datos_catastro',
                           'usa_factor_altura',
                           'usa_factor_comercial',
                           'usa_factor_guia_terreno',
                           'usa_valores_indicados',
                           'version_factor_superficie',
                          ]

def exec_sql(cursor, sql, args):
    cursor.execute(sql, args)
    column_names = [desc[0] for desc in cursor.description]
    # se obtiene el result set, y las tuplas se transforman en listas,
    # para poder modificar los datos
    rows = [list(r) for r in cursor.fetchall()]

    columnas_a_transformar = {
        'calcula_factor_frente_fondo'         : 'bool',
        'eac'                                 : 'int',
        'es_simulacion0'                      : 'bool', 
        'exponente_calculo_coef_superficie'   : 'float',
        'factor_construccion'                 : 'float',
        'factor_terreno'                      : 'float',
        'monto_exencion'                      : 'int',
        'tasa'                                : 'float',
        'tasa_baja'                           : 'float',
        'usa_condicion_especial_construccion' : 'bool',
        'usa_datos_catastro'                  : 'bool',
        'usa_factor_altura'                   : 'bool',
        'usa_factor_comercial'                : 'bool',
        'usa_factor_guia_terreno'             : 'bool',
        'usa_valores_indicados'               : 'bool',
        'version_factor_superficie'           : 'int',
    }

    for row in rows:
        for col in columnas_a_transformar:
            if col in column_names:
                i = column_names.index(col)
                match columnas_a_transformar[col]:
                    case 'bool':
                        if row[i] == 0:
                            row[i] = False
                        elif row[i] == 1:
                            row[i] = True
                    case 'int':
                        if row[i] is not None:
                            row[i] = int(row[i])
                    case 'float':
                        if row[i] is not None:
                            row[i] = float(row[i])

    return rows, [dict(zip(column_names, r)) for r in rows]

def exec_print_sql(cursor, sql, args, headers=None, format=None):
    rows, dicts = exec_sql(cursor, sql, args)
    if (not headers):
        headers = [desc[0] for desc in cursor.description]

    if format:
        frows = format(rows)
    else:
        def format_value(x):
            return f"{x:.0f}" if x is not None and isinstance(x, int) else str(x)
        frows = [[format_value(c) for c in row] for row in rows]

    print(tabulate(frows, headers=headers))

    return rows, dicts

def print_param_proceso(param_proceso):
    print(tabulate(param_proceso.items(), headers=['variable', 'valor']))

def obtiene_cambios(args, objeto, columnas):
    cambios = {}
    for c in columnas:
        if c in args:
            v = args[c]
            if v is not None and (objeto is None or v != objeto[c]):
                cambios[c] = v
                if v == -1:
                    cambios[c] = None
    
    return cambios

def set_param(dict_destino, dict_origen, columnas):
    for c in columnas:
        if c in dict_origen:
            dict_destino[c] = dict_origen[c]

# wrapper que completa la conexion,
# ademas agrega un parametro 'args' con el diccionario de parametros, para facilitar el procesamiento
def set_connection(func):
    @functools.wraps(func)
    def inner(*args, **kwargs):
        if 'connection' not in kwargs:
            with bd_connection.get_connection() as connection:
                with connection.cursor() as cursor:
                    kwargs['connection'] = connection
                    kwargs['cursor'] = cursor
                    return func(*args, **kwargs, args=kwargs)

        if 'cursor' not in kwargs:
            with connection.cursor() as cursor:
                kwargs['cursor'] = cursor
                return func(*args, **kwargs, args=kwargs)

        return func(*args, **kwargs, args=kwargs)
    return inner

@set_connection
def procesa_simulacion(*,
                       connection=None,
                       cursor=None,
                       io=False,
                       to_print=None,
                       exec=True,
                       solo_crea_proceso=False,
                       eac=_EAC,
                       id_catastro=None,
                       id_param_coef_construccion_ml=None,
                       id_param_datos_terreno_linea=None,
                       id_param_datos_terreno_predio=None,
                       id_param_factor_pisos=None,
                       id_param_factor_superficie=None,
                       id_param_proceso=None,
                       id_param_sin_coef_altura=None,
                       id_param_valor_construccion=None,
                       id_param_valor_terreno=None,
                       simulacion=None,
                       ano_proceso=None,
                       ano_depreciacion=None,
                       es_simulacion0=None,
                       exponente_calculo_coef_superficie=None,
                       usa_datos_catastro=None,
                       factor_construccion=None,
                       factor_pisos=None,
                       factor_terreno=None,
                       moneda_simulacion=None,
                       monto_exencion=None,
                       calcula_factor_frente_fondo=None,
                       tasa=None,
                       tasa_baja=None,
                       usa_condicion_especial_construccion=None,
                       usa_factor_altura=None,
                       usa_factor_comercial=None,
                       usa_factor_guia_terreno=None,
                       usa_ml_construccion=None,
                       usa_valores_indicados=None,
                       version_factor_superficie=None,
                       rol=None,
                       cod_comuna=None,
                       id_conjunto_predios=None,
                       descripcion_proceso=None,
                       args=None,
                       ):
    if to_print:
        if to_print == 'coef':
            exec_print_sql(cursor, 
                           sql_coeficientes.SQL_SELECT_COEFICIENTES, 
                           args={'eac': eac}, 
                           headers=sql_coeficientes.HEADERS_COEFICIENTES)
        elif to_print == 'param':
            exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_ULTIMOS_PARAM_PROCESO, 
                           args=[eac], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        elif to_print == 'proc' and simulacion is not None:
            exec_print_sql(cursor, 
                           sql_procesos.SQL_SELECT_SIMULACION, 
                           args=[eac, simulacion], 
                           headers=sql_procesos.HEADERS_PROCESOS)
        elif to_print == 'proc':
            exec_print_sql(cursor, 
                           sql_procesos.SQL_SELECT_PROCESOS, 
                           args=[eac], 
                           headers=sql_procesos.HEADERS_PROCESOS)
        elif to_print == 'tarea':
            exec_print_sql(cursor, 
                           sql_tareas.SQL_SELECT_TAREAS, 
                           args=[], 
                           headers=sql_tareas.HEADERS_TAREAS)
        return

    if not exec:
        # se muestra param_proceso seleccionado
        # con modificaciones indicadas si hay
        param_proceso = {}
        if id_param_proceso:
            print(f'parámetros proceso: id = {id_param_proceso}:')
            _, dicts = exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_PARAM_PROCESO, 
                           args=[id_param_proceso], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        elif simulacion is not None:
            print(f'parámetros proceso simulación {simulacion}:')
            _, dicts = exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_PARAM_PROCESO_SIMULACION, 
                           args=[eac, simulacion], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        else:
            print('parámetros proceso: última simulación:')
            _, dicts = exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO, 
                           args=[eac], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        param_proceso = dicts[0]

        # modificaciones:
        set_param(param_proceso, args, _COLUMNAS_PARAM_PROCESO)
        if ano_proceso is not None:
            if 'ano_depreciacion' not in param_proceso:
                param_proceso['ano_depreciacion'] = ano_proceso
            if 'moneda_simulacion' not in param_proceso:
                param_proceso['moneda_simulacion'] = ano_proceso * 10 + 1

        print()
        print('param_proceso a utilizar:')
        print_param_proceso(param_proceso)
        print()

        if simulacion is not None:
            print(f'simulación {simulacion}:')
            exec_print_sql(cursor, 
                           sql_procesos.SQL_SELECT_SIMULACION, 
                           args=[eac, simulacion], 
                           headers=sql_procesos.HEADERS_PROCESOS)
        return

    # exec es True
    # se crea un proceso, eventualmente tambien un param proceso,
    # se muestran, se pide confirmacion antes de ejecutar

    # determinamos param proceso a usar como base
    if id_param_proceso:
        _, dicts = exec_sql(cursor, 
                            sql_param_proceso.SQL_SELECT_PARAM_PROCESO, 
                            [id_param_proceso])
    elif simulacion is not None:
        _, dicts = exec_sql(cursor, 
                            sql_param_proceso.SQL_SELECT_PARAM_PROCESO_SIMULACION, 
                            [eac, simulacion])
    else:
        _, dicts = exec_sql(cursor, 
                            sql_param_proceso.SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO, 
                            [eac])
    param_proceso = dicts[0]
    id_param_proceso_base = param_proceso['id']

    if io:
        if id_param_proceso:
            print(f'param proceso base: {id_param_proceso_base}')
        elif simulacion is not None:
            print(f'param proceso base: {id_param_proceso_base} (correspondiente a simulación {simulacion})')
        else:
            print(f'param proceso base: {id_param_proceso_base} (último utilizado)')

    # se obtienen diferencias con param_proceso base
    cambios = obtiene_cambios(args, param_proceso, _COLUMNAS_PARAM_PROCESO)
    if not cambios:
        if io:
            print(f'la simulación usará param_proceso id={id_param_proceso_base}')
        id_param_proceso = id_param_proceso_base

    if cambios:
        nombre = 'param_proceso creado automaticamente'
        if io:
            print(f'se creará un nuevo param_proceso, a partir de param_proceso id={id_param_proceso_base},'
                  ' con los siguientes cambios:')
            for c in cambios:
                print(f'    {c}: {cambios[c]}')
            nombre = input('\ningrese un nombre para el nuevo registro param_proceso: ').strip().lower()

        # se genera un nuevo param_proceso copiando el param_proceso base
        id_nuevo_param_proceso = sql_param_proceso.copia_param_proceso(cursor, 
                                                                       id_param_proceso_base,
                                                                       nombre,
                                                                       cambios)
        id_param_proceso = id_nuevo_param_proceso
        if io:
            print(f'se ha creado un nuevo param_proceso con id={id_nuevo_param_proceso}')

    simulacion_base = simulacion
    msj = 'se creará un nuevo proceso'
    if simulacion_base is None:
        id_proceso_creado = sql_procesos.crea_proceso(cursor, id_param_proceso)
        _, dicts = exec_sql(cursor, 
                            sql_procesos.SQL_SELECT_SIMULACION_POR_ID,
                            args=[id_proceso_creado])
        proceso = dicts[0]
    else:
        _, dicts = exec_sql(cursor, 
                            sql_procesos.SQL_SELECT_SIMULACION, 
                            args=[eac, simulacion_base])
        proceso = dicts[0]
        id_proceso_creado = sql_procesos.copia_proceso(cursor, proceso['id'], id_param_proceso)
        msj += f' a partir de la simulación {simulacion_base}'

    if descripcion_proceso:
        sql_procesos.set_descripcion_proceso(cursor, id_proceso_creado, descripcion_proceso)

    cambios = obtiene_cambios(args, None, ['cod_comuna',
                                           'id_conjunto_predios',
                                           'rol',
                                           'id_catastro',
                                           'usa_ml_construccion',
                                           'id_param_coef_construccion_ml',
                                           'id_param_datos_terreno_linea',
                                           'id_param_datos_terreno_predio',
                                           'id_param_factor_pisos',
                                           'id_param_factor_superficie',
                                           'id_param_sin_coef_altura',
                                           'id_param_valor_construccion',
                                           'id_param_valor_terreno',
                                           'tasa',
                                           'tasa_baja',
                                          ])
    if cambios:
        msj += ' con los siguientes parámetros:'

    if io:
        print(msj)

        if cambios:
            for c in cambios:
                print(f'    {c}: {cambios[c]}')
        
        # alcance
        if rol:
            print(f'alcance: rol {rol}')
        elif cod_comuna:
            print(f'alcance: comuna {cod_comuna}')
        elif id_conjunto_predios:
            print(f'alcance: conjunto_predios {id_conjunto_predios}')
        else:
            print('alcance: nacional')

        continuar = input('¿desea continuar (s/n)?').strip().lower()
        if continuar != 's':
            connection.rollback()
            return id_proceso_creado

    sql_procesos.update_proceso(cursor, id_proceso_creado, cambios)

    if io:
        print(f'se ha creado un nuevo proceso con id={id_proceso_creado}')

    if solo_crea_proceso:
        return id_proceso_creado

    connection.commit()
    if io:
        print(f'simulando rol={rol}'
              f', comuna={cod_comuna}'
              f', conjunto_predios={id_conjunto_predios}...')
    sql_procesos.simula(cursor, id_proceso_creado)
    connection.commit()
    return id_proceso_creado
