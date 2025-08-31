from tabulate import tabulate

from . import sql_param_proceso
from . import sql_procesos
from bd import bd_connection

_EAC = '19'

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
        'factor_construccion'                 : 'float',
        'factor_terreno'                      : 'float',
        'monto_exencion'                      : 'int',
        'usa_condicion_especial_construccion' : 'bool',
        'usa_datos_catastro'                  : 'bool',
        'usa_factor_altura'                   : 'bool',
        'usa_factor_comercial'                : 'bool',
        'usa_factor_guia_terreno'             : 'bool',
        'usa_valores_indicados'               : 'bool',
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
                        row[i] = int(row[i])
                    case 'float':
                        row[i] = float(row[i])

    return rows, [dict(zip(column_names, r)) for r in rows]

def exec_print_sql(cursor, sql, args, headers=None):
    rows, dicts = exec_sql(cursor, sql, args)
    if (not headers):
        headers = [desc[0] for desc in cursor.description]

    print(tabulate(rows, headers=headers))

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
    
    return cambios

def _procesa_simulacion(*,
                        connection=None,
                        cursor=None,
                        io=False,
                        to_print=None,
                        exec=True,
                        eac=_EAC,
                        id_param_proceso=None,
                        simulacion=None,
                        ano_proceso=None,
                        ano_depreciacion=None,
                        es_simulacion0=None,
                        usa_datos_catastro=None,
                        factor_construccion=None,
                        factor_terreno=None,
                        moneda_simulacion=None,
                        monto_exencion=None,
                        calcula_factor_frente_fondo=None,
                        usa_condicion_especial_construccion=None,
                        usa_factor_altura=None,
                        usa_factor_comercial=None,
                        usa_factor_guia_terreno=None,
                        usa_valores_indicados=None,
                        rol=None,
                        cod_comuna=None,
                        id_conjunto_predios=None,
                        args=None,
                        ):
    if to_print:
        if to_print == 'param':
            exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_ULTIMOS_PARAM_PROCESO, 
                           args=[eac], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        elif to_print == 'proc':
            exec_print_sql(cursor, 
                           sql_procesos.SQL_SELECT_PROCESOS, 
                           args=[eac], 
                           headers=sql_procesos.HEADERS_PROCESOS)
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

        # generalizar la creacion del dict si es posible!

        # modificaciones:
        if ano_proceso:
            param_proceso['ano_proceso'] = ano_proceso
            param_proceso['ano_depreciacion'] = ano_proceso
            param_proceso['moneda_simulacion'] = ano_proceso * 10 + 1

        if ano_depreciacion:
            param_proceso['ano_depreciacion'] = ano_depreciacion

        if calcula_factor_frente_fondo is not None:
            param_proceso['calcula_factor_frente_fondo'] = calcula_factor_frente_fondo

        if eac is not None:
            param_proceso['eac'] = eac

        if es_simulacion0 is not None:
            param_proceso['es_simulacion0'] = es_simulacion0

        if factor_construccion:
            param_proceso['factor_construccion'] = factor_construccion
                    
        if factor_terreno:
            param_proceso['factor_terreno'] = factor_terreno

        if moneda_simulacion:
            param_proceso['moneda_simulacion'] = moneda_simulacion

        if monto_exencion:
            param_proceso['monto_exencion'] = monto_exencion

        if usa_condicion_especial_construccion is not None:
            param_proceso['usa_condicion_especial_construccion'] = usa_condicion_especial_construccion

        if usa_datos_catastro is not None:
            param_proceso['usa_datos_catastro'] = usa_datos_catastro

        if usa_factor_altura is not None:
            param_proceso['usa_factor_altura'] = usa_factor_altura

        if usa_factor_comercial is not None:
            param_proceso['usa_factor_comercial'] = usa_factor_comercial

        if usa_factor_guia_terreno is not None:
            param_proceso['usa_factor_guia_terreno'] = usa_factor_guia_terreno

        if usa_valores_indicados is not None:
            param_proceso['usa_valores_indicados'] = usa_valores_indicados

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
    elif simulacion:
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
        elif simulacion:
            print(f'param proceso base: {id_param_proceso_base} (correspondiente a simulación {simulacion})')
        else:
            print(f'param proceso base: {id_param_proceso_base} (último utilizado)')

    # se obtienen diferencias con param_proceso base
    cambios = obtiene_cambios(args, param_proceso, ['ano_proceso',
                                                    'ano_depreciacion',
                                                    'calcula_factor_frente_fondo',
                                                    'eac',
                                                    'es_simulacion0',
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
                                                    ])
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

    cambios = obtiene_cambios(args, None, ['cod_comuna',
                                           'id_conjunto_predios',
                                           'rol',
                                          ])
    if cambios:
        msj += ' con los siguientes parámetros:'

    if io:
        print(msj)

        if cambios:
            for c in cambios:
                print(f'    {c}: {cambios[c]}')

        continuar = input('¿desea continuar (s/n)?').strip().lower()
        if continuar != 's':
            connection.rollback()
            return

    sql_procesos.update_proceso(cursor, id_proceso_creado, cambios)

    if io:
        print(f'se ha creado un nuevo proceso con id={id_proceso_creado}')

    connection.commit()
    if io:
        print(f'simulando rol={rol}'
              f', comuna={cod_comuna}'
              f', conjunto_predios={id_conjunto_predios}...')
    sql_procesos.simula(cursor, id_proceso_creado)
    connection.commit()

def procesa_simulacion(*args, **kwargs):
    if 'connection' not in kwargs:
        with bd_connection.get_connection() as connection:
            with connection.cursor() as cursor:
                kwargs['connection'] = connection
                kwargs['cursor'] = cursor
                _procesa_simulacion(*args, **kwargs, args=kwargs)
                return

    if 'cursor' not in kwargs:
        with connection.cursor() as cursor:
            kwargs['cursor'] = cursor
            _procesa_simulacion(*args, **kwargs, args=kwargs)
            return

    # connection y cursor vienen en los parametros
    _procesa_simulacion(*args, **kwargs, args=kwargs)
