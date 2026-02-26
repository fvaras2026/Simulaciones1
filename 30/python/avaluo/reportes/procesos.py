#!/usr/bin/env python3

import argparse

from bd import bd_connection
from . import sql_procesos
from .print_sql import exec_print_sql

_EAC = '17'

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    
    parser.add_argument(dest='simulacion',
                        type=int,
                        nargs='*',
                        metavar='SIM',
                        help='simulación requerida')

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            if args.simulacion:
                sim = str(args.simulacion).replace('[', '(').replace(']', ')')
                exec_print_sql(cursor, 
                               sql_procesos.SQL_SELECT_SIMULACION.format(simulacion=sim),
                               # TODO: llevar parametro args a diccionario
                               args=[_EAC], 
                               headers=sql_procesos.HEADERS_PROCESOS)
            else:
                exec_print_sql(cursor, 
                               sql_procesos.SQL_SELECT_PROCESOS, 
                               # TODO: llevar parametro args a diccionario
                               args=[_EAC], 
                               headers=sql_procesos.HEADERS_PROCESOS)
