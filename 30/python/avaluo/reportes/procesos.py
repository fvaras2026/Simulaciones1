#!/usr/bin/env python3

import argparse

from bd import bd_connection
from . import sql_procesos
from . import sql_select
from .print_sql import exec_print_sql

_EAC = '17'

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    
    parser.add_argument(dest='simulacion',
                        type=int,
                        nargs='*',
                        metavar='SIM',
                        help='simulaciones')

    parser.add_argument('-r, --resultados',
                        dest='resultados',
                        action=argparse.BooleanOptionalAction,
                        help='muestra resultados de la simulación (default: False)')
    
    parser.add_argument('-d',
                        dest='detalle',
                        action=argparse.BooleanOptionalAction,
                        help='muestra detalle de las simulaciones (default: False)')
    
    parser.add_argument('-n',
                        dest='num_simulaciones',
                        type=int,
                        default=5,
                        metavar='NUM_SIMULACIONES',
                        help='número de simulaciones a mostrar')

    args = parser.parse_args()
    
    '''
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            if args.simulacion:
                sim = str(args.simulacion).replace('[', '(').replace(']', ')')
                if args.resultados:
                    exec_print_sql(cursor, 
                                   sql_procesos.SQL_SELECT_RESULTADOS.format(simulacion=sim),
                                   args=[_EAC], 
                                   headers=sql_procesos.HEADERS_RESULTADOS)
                else:
                    exec_print_sql(cursor, 
                                   sql_procesos.SQL_SELECT_SIMULACION.format(simulacion=sim),
                                   args=[_EAC], 
                                   headers=sql_procesos.HEADERS_PROCESOS)
            else:
                exec_print_sql(cursor, 
                               sql_procesos.SQL_SELECT_PROCESOS, 
                               args=[_EAC], 
                               headers=sql_procesos.HEADERS_PROCESOS)
    '''

    '''
    print(args)

    extension = None
    if args.detalle:
        extension = 'detalle'

    print(sql_select.crea_select_headers(sql_procesos.COLUMNAS_PROCESOS, extension))
    sql = sql_select.crea_select(sql_procesos.COLUMNAS_PROCESOS, extension, sql_procesos.FROM_PROCESOS)
    if args.simulacion:
        sim = str(args.simulacion).replace('[', '(').replace(']', ')')
        sql = sql_select.agrega_condicion(sql, f's.simulacion in {sim}')
    sql = sql_select.cierra_select(sql, sql_procesos.FIN_PROCESOS)
    sql = sql.replace('{num_simulaciones}', args.num_simulaciones.__str__())

    print(sql)
    '''

    sql = None

    if not args.resultados: # args.resultados pendiente
        extension = None
        if args.detalle:
            extension = 'detalle'

        headers = sql_select.crea_select_headers(sql_procesos.COLUMNAS_PROCESOS, extension)

        sql = sql_select.crea_select(sql_procesos.COLUMNAS_PROCESOS, extension, sql_procesos.FROM_PROCESOS)
        if args.simulacion:
            sim = str(args.simulacion).replace('[', '(').replace(']', ')')
            sql = sql_select.agrega_condicion(sql, f's.simulacion in {sim}')
        sql = sql_select.cierra_select(sql, sql_procesos.FIN_PROCESOS)
        sql = sql.replace('{num_simulaciones}', args.num_simulaciones.__str__())

    if sql:
        with bd_connection.get_connection() as connection:
            with connection.cursor() as cursor:
                exec_print_sql(cursor, sql, args=[_EAC], headers=headers)
