#!/usr/bin/env python3

import argparse

from bd import bd_connection
from . import sql_param_compuesto
from .print_sql import exec_print_sql

_EAC = '17'

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='param_compuesto simulaciones')
    
    '''
    parser.add_argument('-n',
                        dest='num_param_proceso',
                        type=int,
                        default=5,
                        metavar='NUM_PARAM_PROCESO',
                        help='número de param_proceso a mostrar')
    '''

    args = parser.parse_args()

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exec_print_sql(cursor, 
                           sql=sql_param_compuesto.SQL_SELECT_PARAM_COMPUESTO_ACTIVO,
                           args={'eac': _EAC}, 
                           headers=sql_param_compuesto.HEADERS_PARAM_COMPUESTO)
