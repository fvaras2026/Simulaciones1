#!/usr/bin/env python3

import argparse
import sql_param_proceso
import sql_procesos

from bd_connection import get_connection
from tabulate import tabulate

_EAC = '19'

def exec_print_sql(cursor, sql, args, headers=None):
    cursor.execute(sql, args)
    column_names = [desc[0] for desc in cursor.description]
    if (not headers):
        headers = column_names
    # se obtiene el result set, y las tuplas se transforman en listas,
    # para poder modificar los datos
    rows = [list(r) for r in cursor.fetchall()]

    indices_decimal2int_columns = []
    for column in ['monto_exencion']:
        if column in column_names:
            indices_decimal2int_columns.append(column_names.index(column))

    indices_int2boolean_columns = []
    for column in ['calcula_factor_frente_fondo',
                   'es_simulacion0', 
                   'usa_condicion_especial_construccion',
                   'usa_datos_catastro',
                   'usa_factor_altura',
                   'usa_factor_comercial',
                   'usa_factor_guia_terreno',
                   'usa_valores_indicados',
                   ]:
        if column in column_names:
            indices_int2boolean_columns.append(column_names.index(column))

    for row in rows:
        for col in indices_decimal2int_columns:
            row[col] = int(row[col])
        for col in indices_int2boolean_columns:
            if row[col] == 0:
                row[col] = False
            elif row[col] == 1:
                row[col] = True
    print(tabulate(rows, headers=headers))

    if len(rows) == 1:
        return dict(zip(column_names, rows[0]))

def print_param_proceso(param_proceso):
    print(tabulate(param_proceso.items(), headers=['variable', 'valor']))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    parser.add_argument('-a, --ano_proceso',
                        dest='ano_proceso',
                        type=int,
                        metavar='ano_proceso')
    parser.add_argument('-c, --coef_construccion',
                        dest='coef_construccion',
                        type=float,
                        metavar='coef_construccion')
    parser.add_argument('-d, --ano_depreciacion',
                        dest='ano_depreciacion',
                        type=int,
                        metavar='ano_depreciacion')
    parser.add_argument('-e, --eac',
                        dest='eac',
                        type=int,
                        default=_EAC,
                        help="EAC (default: '19')")
    '''
    parser.add_argument('--sim0',
                        dest='es_simulacion0',
                        type=int,
                        choices=[0, 1],
                        metavar='es_simulacion0')
    '''
    parser.add_argument('--sim0',
                        dest='es_simulacion0',
                        action='store_true')
    parser.add_argument('--sim0-',
                        dest='es_simulacion0',
                        action='store_false')
    parser.add_argument('--id_param_proceso',
                        dest='id_param_proceso',
                        type=int,
                        metavar='id_param_proceso')
    parser.add_argument('--moneda_simulacion',
                        dest='moneda_simulacion',
                        type=int,
                        metavar='moneda_simulacion')
    parser.add_argument('--monto_exencion',
                        dest='monto_exencion',
                        type=int,
                        metavar='monto_exencion')
    parser.add_argument('-p, --print',
                        dest='print',
                        type=lambda s: s.lower(),
                        choices=['param', 'proc'])
    parser.add_argument('-s, --simulacion',
                        dest='simulacion',
                        type=int,
                        metavar='simulacion')
    parser.add_argument('-t, --coef_terreno',
                        dest='coef_terreno',
                        type=float,
                        metavar='coef_terreno')
    parser.add_argument('-x, --exec',
                        dest='exec',
                        action=argparse.BooleanOptionalAction)
    parser.set_defaults(exec=False)
    args = parser.parse_args()

    with get_connection() as connection:
        with connection.cursor() as cursor:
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
            else:
                if not args.exec:
                    # se muestra param_proceso seleccionado
                    # con modificaciones indicadas si hay
                    param_proceso = {}
                    if args.id_param_proceso:
                        print(f'parámetros proceso: id = {args.id_param_proceso}:')
                        param_proceso = exec_print_sql(cursor, 
                                       sql_param_proceso.SQL_SELECT_PARAM_PROCESO, 
                                       args=[args.id_param_proceso], 
                                       headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                    elif args.simulacion is not None:
                        print(f'parámetros proceso simulación {args.simulacion}:')
                        param_proceso = exec_print_sql(cursor, 
                                       sql_param_proceso.SQL_SELECT_PARAM_PROCESO_SIMULACION, 
                                       args=[args.eac, args.simulacion], 
                                       headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                    else:
                        print('parámetros proceso: última simulación:')
                        param_proceso = exec_print_sql(cursor, 
                                       sql_param_proceso.SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO, 
                                       args=[args.eac], 
                                       headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                
                    # modificaciones:
                    if args.ano_proceso:
                        param_proceso['ano_proceso'] = args.ano_proceso
                        param_proceso['moneda_simulacion'] = args.ano_proceso * 10 + 1

                    if args.moneda_simulacion:
                        param_proceso['moneda_simulacion'] = args.moneda_simulacion

                    if args.ano_depreciacion:
                        param_proceso['ano_depreciacion'] = args.ano_depreciacion

                    if args.coef_terreno:
                        param_proceso['factor_terreno'] = args.coef_terreno

                    if args.coef_construccion:
                        param_proceso['factor_construccion'] = args.coef_construccion
                    
                    if args.monto_exencion:
                        param_proceso['monto_exencion'] = args.monto_exencion

                    # if args.es_simulacion0 is not None:
                    #     param_proceso['es_simulacion0'] = args.es_simulacion0

                    print('param_proceso a utilizar:')
                    print_param_proceso(param_proceso)

                if args.exec:
                    # se crea un proceso, eventualmente tambien un param proceso,
                    # se muestran, se pide confirmacion antes de ejecutar
                    respuesta = input('¿simulamos? (s/n): ').strip().lower()
                    if respuesta in ('s', 'y'):
                        print('simulando...')
