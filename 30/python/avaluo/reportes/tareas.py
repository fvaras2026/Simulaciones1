# -*- coding: utf-8 -*-

import argparse

from bd import bd_connection
from . import sql_select
from . import sql_tareas
from .print_sql import exec_print_sql

_EAC = '17'

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='tareas simulaciones')
    
    parser.add_argument('-d, --duracion_tareas',
                        dest='duracion_tareas',
                        action=argparse.BooleanOptionalAction,
                        help='muestra duración de las tareas (default: False)')

    parser.add_argument('-D, --duracion_simulaciones',
                        dest='duracion_simulaciones',
                        action=argparse.BooleanOptionalAction,
                        help='muestra duración de las simulaciones (default: False)')

    parser.add_argument('-n',
                        dest='num_tareas',
                        type=int,
                        default=20,
                        metavar='NUM_TAREAS',
                        help='número de tareas a mostrar')

    parser.add_argument('-s',
                        dest='simulacion',
                        type=int,
                        metavar='SIMULACION',
                        help='simulación')

    args = parser.parse_args()

    '''
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exec_print_sql(cursor, 
                           sql=_SQL_SELECT_TAREAS.replace('{num_tareas}', f'{args.num_tareas}'),
                           headers=_HEADERS_TAREAS)
    '''

    labels = []

    if args.duracion_tareas:
        headers = sql_tareas.HEADERS_DURACION_TAREAS
        sql = sql_tareas.DURACION_TAREAS
        sql = sql.replace('{simulacion}', f' and s.simulacion = {args.simulacion} ' if args.simulacion else '')
    elif args.duracion_simulaciones:
        headers = sql_tareas.HEADERS_DURACION_SIMULACIONES
        sql = sql_tareas.DURACION_SIMULACIONES
        sql = sql.replace('{simulacion}', f' and s.simulacion = {args.simulacion} ' if args.simulacion else '')
    else:
        headers = sql_select.crea_select_headers(sql_tareas.COLUMNAS_TAREAS, labels)
        sql = sql_select.crea_select(sql_tareas.COLUMNAS_TAREAS, labels, sql_tareas.FROM_TAREAS)
        sql = sql_select.agrega_condicion(sql, f"s.eac = '{_EAC}'")
        if args.simulacion:
            sql = sql_select.agrega_condicion(sql, f's.simulacion = {args.simulacion}')
        sql = sql_select.cierra_select(sql, sql_tareas.FIN_TAREAS)
        sql = sql.replace('{num_tareas}', args.num_tareas.__str__())

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exec_print_sql(cursor, sql, headers=headers)
