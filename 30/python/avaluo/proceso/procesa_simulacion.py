import functools
from tabulate import tabulate

from . import sql_param_proceso
from . import sql_procesos
from bd import bd_connection

_EAC = '19'

_COLUMNAS_PARAM_PROCESO = ['ano_depreciacion',
                           'ano_proceso',
                           'calcula_factor_frente_fondo',
                           'eac',
                           'es_simulacion0',
                           'exponente_calculo_coef_superficie',
                           'min_coef_superficie',
                           'factor_construccion',
                           'factor_terreno',
                           'moneda_simulacion',
                           'monto_exencion',
                           'monto_cambio_tasa',
                           'exencion_plenos_derechos',
                           'cuota_base_minima',
                           'usa_condicion_especial_construccion',
                           'usa_datos_catastro',
                           'usa_factor_altura',
                           'usa_factor_comercial',
                           'usa_factor_guia_terreno',
                           'usa_valores_indicados',
                           'version_factor_superficie',
                          ]

_COLUMNAS_A_TRANSFORMAR = {
        'calcula_factor_frente_fondo'         : 'bool',
        'eac'                                 : 'int',
        'es_simulacion0'                      : 'bool', 
        'exponente_calculo_coef_superficie'   : 'float',
        'min_coef_superficie'                 : 'float',
        'factor_construccion'                 : 'float',
        'factor_terreno'                      : 'float',
        'monto_exencion'                      : 'int',
        'monto_cambio_tasa'                   : 'int',
        'exencion_plenos_derechos'            : 'int',
        'cuota_base_minima'                   : 'int',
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

def _transforma_columna(valor, nombre_columna):
    if valor is not None and nombre_columna in _COLUMNAS_A_TRANSFORMAR:
        match _COLUMNAS_A_TRANSFORMAR[nombre_columna]:
            case 'bool':
                if valor == 0:
                    return False
                elif valor == 1:
                    return True
            case 'int':
                return int(valor)
            case 'float':
                return float(valor)

    return valor

def exec_sql(cursor, sql, args):
    cursor.execute(sql, args)
    column_names = [desc[0] for desc in cursor.description]
    # se obtiene el result set, y las tuplas se transforman en listas,
    # para poder modificar los datos
    rows = [list(r) for r in cursor.fetchall()]

    for row in rows:
        for col in column_names:
            i = column_names.index(col)
            row[i] = _transforma_columna(row[i], col)

    return rows, [dict(zip(column_names, r)) for r in rows]

def obtiene_cambios(args, objeto, columnas):
    # args: diccionario con los parametros de la invocacion a procesa_simulacion
    # objeto: diccionario con los datos del param_proceso base, o None si no hay un param_proceso base
    # columnas: lista de columnas a comparar entre args y objeto

    # print('*** obtiene_cambios ***')
    # print(f'args: {args}')
    # print(f'objeto: {objeto}')
    # print(f'columnas: {columnas}')
    cambios = {}
    for c in columnas:
        if c in args:
            v = args[c]
            if v is not None: # si v es None, el parametro no fue indicado, no representa un cambio
                              # TODO: revisar, lo anterior es el caso general, pero parece que en algun caso None implica cambios...
                # normalizamos tipos antes de comparar
                if objeto is not None and objeto[c] is not None:
                    v = _transforma_columna(v, c)
                    objeto[c] = _transforma_columna(objeto[c], c)
                # if v is not None and (objeto is None or v != objeto[c]):
                if (objeto is None or  # si objeto param_proceso de la bd null, todo es cambio
                    objeto[c] is None or       
                    v != objeto[c]):
                    # print(f'cambio detectado en {c}: {objeto[c] if objeto else None} -> {v}')
                    # print(f'- tipos: {type(objeto[c]) if objeto else None} -> {type(v)}')
                    cambios[c] = v
                    if v == -1:
                        # -1 es usado para deshabilitar un parametro (id_param_... = None)
                        cambios[c] = None

    # print(f'cambios: {cambios}')
    return cambios

def set_param(dict_destino, dict_origen, columnas):
    for c in columnas:
        if c in dict_origen:
            dict_destino[c] = dict_origen[c]

# wrapper que completa la conexion, normaliza algunos parametros,
# y agrega un parametro 'args' con el diccionario de parametros, para facilitar el procesamiento
def set_conn_y_args(func):
    @functools.wraps(func)
    def inner(*args, **kwargs):
        if 'cod_comuna' in kwargs:
            s = kwargs['cod_comuna']
            if s:
                kwargs['cod_comuna'] = s.zfill(5)
            else:
                kwargs['cod_comuna'] = None # si param = '' (desde GUI), se reemplaza por None

        if 'rol' in kwargs:
            s = kwargs['rol']
            if s:
                kwargs['rol'] = s.zfill(15)
            else:
                kwargs['rol'] = None # si param = '' (desde GUI), se reemplaza por None

        if 'id_conjunto_predios' in kwargs:
            s = kwargs['id_conjunto_predios']
            if s:
                if isinstance(s, str):
                    kwargs['id_conjunto_predios'] = int(s)
            else:
                kwargs['id_conjunto_predios'] = None # si param = '' (desde GUI), se reemplaza por None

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

@set_conn_y_args
def procesa_simulacion(*,
                       connection=None,
                       cursor=None,
                       io=False,
                       solo_crea_proceso=False,
                       eac=_EAC,
                       id_catastro=None,
                       id_param_bam=None,
                       id_param_coef_construccion_ml=None,
                       id_param_dfl2=None,
                       id_param_datos_terreno_linea=None,
                       id_param_datos_terreno_predio=None,
                       id_param_factor_construccion=None,
                       id_param_factor_pisos=None,
                       id_param_factor_superficie=None,
                       id_param_proceso=None,
                       id_param_sin_coef_altura=None,
                       id_param_sne=None,
                       id_param_ubicacion=None,
                       id_param_valor_construccion=None,
                       id_param_valor_terreno=None,
                       simulacion=None,
                       ano_proceso=None,
                       ano_depreciacion=None,
                       es_simulacion0=None,
                       exponente_calculo_coef_superficie=None,
                       min_coef_superficie=None,
                       usa_datos_catastro=None,
                       factor_construccion=None,
                       factor_pisos=None,
                       factor_terreno=None,
                       moneda_simulacion=None,
                       monto_exencion=None,
                       monto_cambio_tasa=None,
                       exencion_plenos_derechos=None,
                       cuota_base_minima=None,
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
    # se crea un proceso, eventualmente tambien un param proceso,
    # se muestran, se pide confirmacion antes de ejecutar

    print('*** procesa_simulacion ***')
    print(f'args: {args}')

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
            ''' comento esto mientras pruebo, para no tener que confirmar cada vez...
            nombre = input('\ningrese un nombre para el nuevo registro param_proceso: ').strip().lower()
            '''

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
                                           'id_param_bam',
                                           'id_param_coef_construccion_ml',
                                           'id_param_dfl2',
                                           'id_param_datos_terreno_linea',
                                           'id_param_datos_terreno_predio',
                                           'id_param_factor_construccion',
                                           'id_param_factor_pisos',
                                           'id_param_factor_superficie',
                                           'id_param_sin_coef_altura',
                                           'id_param_sne',
                                           'id_param_ubicacion',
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

        ''' comento esto mientras pruebo, para no tener que confirmar cada vez...
        continuar = input('¿desea continuar (s/n)?').strip().lower()
        if continuar != 's':
            connection.rollback()
            return id_proceso_creado
        '''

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
    # sql_procesos.simula(cursor, id_proceso_creado)
    if io:
        print('simulacion finalizada')
    connection.commit()
    return id_proceso_creado
