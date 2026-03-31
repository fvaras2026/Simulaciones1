#!/usr/bin/env python3

import argparse

from bd import bd_connection
from . import sql_param_compuesto
from . import sql_select
from .print_sql import exec_print_sql

_EAC = '17'

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='param_compuesto simulaciones')
    
    parser.add_argument('-a',
                        dest='activo',
                        action=argparse.BooleanOptionalAction,
                        help='muestra param_compuesto activos (default: False)')

    parser.add_argument('-n',
                        dest='nombre',
                        type=str,
                        metavar='NOMBRE',
                        help='nombre del param_compuesto')

    args = parser.parse_args()

    labels = []
    headers = sql_select.crea_select_headers(sql_param_compuesto.COLUMNAS_PARAM_COMPUESTO, labels)
    sql = sql_select.crea_select(sql_param_compuesto.COLUMNAS_PARAM_COMPUESTO, labels, sql_param_compuesto.FROM_PARAM_COMPUESTO)
    if args.activo:
        sql = sql_select.agrega_condicion(sql, 'pc.activo = 1')
    if args.nombre:
        sql = sql_select.agrega_condicion(sql, f"pc.nombre = '{args.nombre}'")
    else:
        sql = sql_select.agrega_condicion(sql, f"pc.eac='{_EAC}'")
        sql = sql_select.agrega_condicion(sql, 'pc.activo = 1')
    sql = sql_select.cierra_select(sql, sql_param_compuesto.FIN_PARAM_COMPUESTO)

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            # exec_print_sql(cursor, 
            #                sql=sql_param_compuesto.SQL_SELECT_PARAM_COMPUESTO_ACTIVO,
            #                args={'eac': _EAC}, 
            #                headers=sql_param_compuesto.HEADERS_PARAM_COMPUESTO)
            exec_print_sql(cursor, sql, headers=headers)
