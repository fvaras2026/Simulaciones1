#!/usr/bin/env python3

import argparse
import sql_param_proceso
import sql_procesos

from bd_connection import get_connection
from tabulate import tabulate

_EAC = '19'

# TODO: revisar si se estan definiendo los parametros del proceso, y si estan todos los de param_proceso
# TODO: agregar parámetros rol, comuna, nacional (default)
# TODO: agregar ejecucion!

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
        v = getattr(args, c)
        if v is not None and (objeto is None or v != objeto[c]):
            cambios[c] = v
    
    return cambios

def procesa(cursor, args):
    if args.print:
        if args.print == 'param':
            exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_ULTIMOS_PARAM_PROCESO, 
                           args=[args.eac], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        elif args.print == 'proc':
            exec_print_sql(cursor, 
                           sql_procesos.SQL_SELECT_PROCESOS, 
                           args=[args.eac], 
                           headers=sql_procesos.HEADERS_PROCESOS)
        return

    if not args.exec:
        # se muestra param_proceso seleccionado
        # con modificaciones indicadas si hay
        param_proceso = {}
        if args.id_param_proceso:
            print(f'parámetros proceso: id = {args.id_param_proceso}:')
            _, dicts = exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_PARAM_PROCESO, 
                           args=[args.id_param_proceso], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        elif args.simulacion is not None:
            print(f'parámetros proceso simulación {args.simulacion}:')
            _, dicts = exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_PARAM_PROCESO_SIMULACION, 
                           args=[args.eac, args.simulacion], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        else:
            print('parámetros proceso: última simulación:')
            _, dicts = exec_print_sql(cursor, 
                           sql_param_proceso.SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO, 
                           args=[args.eac], 
                           headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
        param_proceso = dicts[0]
        
        # modificaciones:
        if args.ano_proceso:
            param_proceso['ano_proceso'] = args.ano_proceso
            param_proceso['ano_depreciacion'] = args.ano_proceso
            param_proceso['moneda_simulacion'] = args.ano_proceso * 10 + 1

        if args.ano_depreciacion:
            param_proceso['ano_depreciacion'] = args.ano_depreciacion

        if args.calcula_factor_frente_fondo is not None:
            param_proceso['calcula_factor_frente_fondo'] = args.calcula_factor_frente_fondo

        if args.eac is not None:
            param_proceso['eac'] = args.eac

        if args.es_simulacion0 is not None:
            param_proceso['es_simulacion0'] = args.es_simulacion0

        if args.factor_construccion:
            param_proceso['factor_construccion'] = args.factor_construccion
                    
        if args.factor_terreno:
            param_proceso['factor_terreno'] = args.factor_terreno

        if args.moneda_simulacion:
            param_proceso['moneda_simulacion'] = args.moneda_simulacion

        if args.monto_exencion:
            param_proceso['monto_exencion'] = args.monto_exencion

        if args.usa_condicion_especial_construccion is not None:
            param_proceso['usa_condicion_especial_construccion'] = args.usa_condicion_especial_construccion

        if args.usa_datos_catastro is not None:
            param_proceso['usa_datos_catastro'] = args.usa_datos_catastro

        if args.usa_factor_altura is not None:
            param_proceso['usa_factor_altura'] = args.usa_factor_altura

        if args.usa_factor_comercial is not None:
            param_proceso['usa_factor_comercial'] = args.usa_factor_comercial

        if args.usa_factor_guia_terreno is not None:
            param_proceso['usa_factor_guia_terreno'] = args.usa_factor_guia_terreno

        if args.usa_valores_indicados is not None:
            param_proceso['usa_valores_indicados'] = args.usa_valores_indicados

        print()
        print('param_proceso a utilizar:')
        print_param_proceso(param_proceso)

        print()

        if args.simulacion is not None:
            print(f'simulación {args.simulacion}:')
            exec_print_sql(cursor, 
                           sql_procesos.SQL_SELECT_SIMULACION, 
                           args=[args.eac, args.simulacion], 
                           headers=sql_procesos.HEADERS_PROCESOS)
        return

    # args.exec es True
    # se crea un proceso, eventualmente tambien un param proceso,
    # se muestran, se pide confirmacion antes de ejecutar

    # determinamos param proceso a usar como base
    if args.id_param_proceso:
        _, dicts = exec_sql(cursor, 
                            sql_param_proceso.SQL_SELECT_PARAM_PROCESO, 
                            [args.id_param_proceso])
    elif args.simulacion:
        _, dicts = exec_sql(cursor, 
                            sql_param_proceso.SQL_SELECT_PARAM_PROCESO_SIMULACION, 
                            [args.eac, args.simulacion])
    else:
        _, dicts = exec_sql(cursor, 
                            sql_param_proceso.SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO, 
                            [args.eac])
    param_proceso = dicts[0]
    id_param_proceso_base = param_proceso['id']

    if args.id_param_proceso:
        print(f'param proceso base: {id_param_proceso_base}')
    elif args.simulacion:
        print(f'param proceso base: {id_param_proceso_base} (correspondiente a simulación {args.simulacion})')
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
        print(f'la simulación usará param_proceso id={id_param_proceso_base}')
        id_param_proceso = id_param_proceso_base

    if cambios:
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
        print(f'se ha creado un nuevo param_proceso con id={id_nuevo_param_proceso}')

    simulacion_base = args.simulacion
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
                            args=[args.eac, simulacion_base])
        proceso = dicts[0]
        id_proceso_creado = sql_procesos.copia_proceso(cursor, proceso['id'], id_param_proceso)
        msj += f' a partir de la simulación {simulacion_base}'

    cambios = obtiene_cambios(args, None, ['cod_comuna',
                                           'id_conjunto_predios',
                                           'rol',
                                          ])
    if cambios:
        msj += ' con los siguientes parámetros:'

    print(msj)

    if cambios:
        for c in cambios:
            print(f'    {c}: {cambios[c]}')

    continuar = input('¿desea continuar (s/n)?').strip().lower()
    if continuar != 's':
        connection.rollback()
        return

    sql_procesos.update_proceso(cursor, id_proceso_creado, cambios)

    print(f'se ha creado un nuevo proceso con id={id_proceso_creado}')

    connection.commit()
    print(f'simulando rol={args.rol}'
          f', comuna={args.cod_comuna}'
          f', conjunto_predios={args.id_conjunto_predios}...')
    sql_procesos.simula(cursor, id_proceso_creado)
    connection.commit()

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    
    # TODO: faltan parametros: monto_cambio_tasa, monto_exencion_vigente, monto_cambio_tasa_vigente,
    #                          tasa1, tasa2, ver si las tasas van a param_proceso o a proceso,
    #                          tal vez diferentes tasas, unas a param_proceso, otras a proceso

    parser.add_argument('-a, --ano_proceso',
                        dest='ano_proceso',
                        type=int,
                        metavar='AÑO',
                        help=('establece año de procesamiento, usado para calcular la depreciación,'
                              ' y para determinar el vencimiento de exenciones en simulaciones de tipo 0'))

    parser.add_argument('-c, --factor_construccion',
                        dest='factor_construccion',
                        type=float,
                        metavar='COEF',
                        help='establece coeficiente de construcción')

    parser.add_argument('--CAL',
                        dest='usa_factor_altura',
                        action='store_true',
                        help='habilita coeficiente de altura (terreno)')
    parser.add_argument('--CAL-',
                        dest='usa_factor_altura',
                        action='store_false',
                        help='deshabilita coeficiente de altura (terreno)')
    parser.set_defaults(usa_factor_altura=None)

    parser.add_argument('--catastro',
                        dest='usa_datos_catastro',
                        action='store_true',
                        help='usa datos y coeficientes del catastro')
    parser.add_argument('--catastro-',
                        dest='usa_datos_catastro',
                        action='store_false',
                        help='usa datos de la simulación, calcula coeficientes')
    parser.set_defaults(usa_datos_catastro=None)

    parser.add_argument('--CCE',
                        dest='usa_condicion_especial_construccion',
                        action='store_true',
                        help='habilita coeficiente de condición especial (construcción)')
    parser.add_argument('--CCE-',
                        dest='usa_condicion_especial_construccion',
                        action='store_false',
                        help='deshabilita coeficiente de condición especial (construcción)')
    parser.set_defaults(usa_condicion_especial_construccion=None)

    parser.add_argument('--CCO',
                        dest='usa_factor_comercial',
                        action='store_true',
                        help='habilita coeficientes comerciales (corrector y guía) (construcción)')
    parser.add_argument('--CCO-',
                        dest='usa_factor_comercial',
                        action='store_false',
                        help='deshabilita coeficientes comerciales (corrector y guía) (construcción)')
    parser.set_defaults(usa_factor_comercial=None)

    parser.add_argument('--CFF',
                        dest='calcula_factor_frente_fondo',
                        action='store_true',
                        help='habilita coeficiente de frente fondo (terreno)')
    parser.add_argument('--CFF-',
                        dest='calcula_factor_frente_fondo',
                        action='store_false',
                        help='deshabilita coeficiente de frente fondo (terreno)')
    parser.set_defaults(calcula_factor_frente_fondo=None)

    parser.add_argument('--CGT',
                        dest='usa_factor_guia_terreno',
                        action='store_true',
                        help='habilita coeficiente guía terreno')
    parser.add_argument('--CGT-',
                        dest='usa_factor_guia_terreno',
                        action='store_false',
                        help='deshabilita coeficiente guía terreno')
    parser.set_defaults(usa_factor_guia_terreno=None)

    parser.add_argument('--comuna',
                        dest='cod_comuna',
                        type=str,
                        metavar='COD_COMUNA',
                        help='comuna a procesar')

    parser.add_argument('--cp',
                        dest='id_conjunto_predios',
                        type=str,
                        metavar='ID_CONJUNTO_PREDIOS',
                        help='id conjunto de predios a procesar')

    parser.add_argument('-d, --ano_depreciacion',
                        dest='ano_depreciacion',
                        type=int,
                        metavar='AÑO',
                        help=('establece el año para el cálculo de la depreciación'
                              ' (si no se indica,' 
                              ' se utiliza el año de procesamiento en simulaciones normales,' 
                              ' y el año del EAC base en simulaciones de tipo 0)'))

    parser.add_argument('-e, --eac',
                        dest='eac',
                        type=int,
                        default=_EAC,
                        help='establece EAC interno (default: 19) (pendiente reemplazar por EAC negocio)')

    parser.add_argument('--id_param_proceso',
                        dest='id_param_proceso',
                        type=int,
                        metavar='ID',
                        help='establece el id de la tabla param_proceso')

    parser.add_argument('--moneda_simulacion',
                        dest='moneda_simulacion',
                        type=int,
                        metavar='MONEDA',
                        help='establece la moneda de operación (cálculo de giro, ...)')

    parser.add_argument('--monto_exencion',
                        dest='monto_exencion',
                        type=int,
                        metavar='MONTO',
                        help='establece el monto de exención (habitacional o agrícola, dependiendo de la serie)')

    parser.add_argument('-p, --print',
                        dest='print',
                        type=lambda s: s.lower(),
                        choices=['param', 'proc'],
                        help='presenta los últimos procesos (proc) o param_proceso (param)')

    parser.add_argument('-r, --rol',
                        dest='rol',
                        type=str,
                        metavar='ROL_CNP',
                        help='rol a procesar')

    parser.add_argument('-s, --simulacion',
                        dest='simulacion',
                        type=int,
                        metavar='SIM',
                        help='indica la simulación a usar como base')

    parser.add_argument('--sim0',
                        dest='es_simulacion0',
                        action='store_true',
                        help='activa modo simulación 0 (usa datos del catastro, tasas de los EAC, etc.)')
    parser.add_argument('--sim0-',
                        dest='es_simulacion0',
                        action='store_false',
                        help='desactiva modo simulación 0 (opera en modo normal)')
    parser.set_defaults(es_simulacion0=None)

    parser.add_argument('-t, --factor_terreno',
                        dest='factor_terreno',
                        type=float,
                        metavar='COEF',
                        help='establece coeficiente de terreno')

    parser.add_argument('-x, --exec',
                        dest='exec',
                        action=argparse.BooleanOptionalAction,
                        help='indica que se procese la simulación')

    parser.add_argument('--VIN',
                        dest='usa_valores_indicados',
                        action='store_true',
                        help='para una simulación 0, indica que se usen los valores de terreno y construcción indicados, y no los del EAC original'
                        )
    parser.add_argument('--VIN-',
                        dest='usa_valores_indicados',
                        action='store_false',
                        help='desactiva el uso de valores indicados (para sim 0)')
    parser.set_defaults(usa_valores_indicados=None)

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    print()

    with get_connection() as connection:
        with connection.cursor() as cursor:
            procesa(cursor, args)
