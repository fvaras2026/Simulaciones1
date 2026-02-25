#!/usr/bin/env python3

import argparse

from bd import bd_connection
from . import sql_coeficientes
from .print_sql import exec_print_sql

_EAC = '17'

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='coeficientes simulaciones')
    
    parser.add_argument('-n',
                        dest='num_simulaciones',
                        type=int,
                        default=5,
                        metavar='NUM_SIMULACIONES',
                        help='número de simulaciones a mostrar')

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exec_print_sql(cursor, 
                           sql=sql_coeficientes.SQL_SELECT_COEFICIENTES.replace('{num_simulaciones}', f'{args.num_simulaciones}'),
                           args={'eac': _EAC}, 
                           headers=sql_coeficientes.HEADERS_COEFICIENTES)
