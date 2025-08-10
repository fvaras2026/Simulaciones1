#!/usr/bin/env python3

import argparse
import sql_param_proceso
import sql_procesos

from bd_connection import get_connection
from tabulate import tabulate

_EAC = '19'

def exec_print_sql(cursor, sql, eac=None, args=None, headers=None):
    cursor.execute(sql, args if args else [eac])
    column_names = [desc[0] for desc in cursor.description]
    if (not headers):
        headers = column_names
    # se obtiene el result set, y las tuplas se transforman en listas,
    # para poder modificar los datos
    rows = [list(r) for r in cursor.fetchall()]
    indices_decimal2str_columns = []
    for column in ['monto_exencion']:
        if column in column_names:
            indices_decimal2str_columns.append(column_names.index(column))
    for row in rows:
        for col in indices_decimal2str_columns:
            row[col] = str(row[col])
    print(tabulate(rows, headers=headers))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    parser.add_argument('-e, --eac',   
                        dest='eac',   
                        type=int, 
                        default=_EAC,
                        help="EAC (default: '19')")
    parser.add_argument('-p, --print', 
                        dest='print', 
                        type=lambda s: s.lower(), 
                        choices=['param', 'proc'])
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
                                   sql_param_proceso.SQL_SELECT_PARAM_PROCESO, 
                                   eac=args.eac, 
                                   headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                elif args.print == 'proc':
                    exec_print_sql(cursor, 
                                   sql_procesos.SQL_SELECT_PROCESOS, 
                                   eac=args.eac, 
                                   headers=sql_procesos.HEADERS_PROCESOS)
            else:
                if not args.exec:
                    # se muestra parametros con que se procesaria,
                    # con modificaciones indicadas si hay
                    print('parámetros última simulación:')
                    exec_print_sql(cursor, 
                                   sql_param_proceso.SQL_ULTIMO_PARAM_PROCESO_USADO, 
                                   eac=args.eac, 
                                   headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                
                if args.exec:
                    # se crea un proceso, eventualmente tambien un param proceso,
                    # se muestran, se pide confirmacion antes de ejecutar
                    respuesta = input('¿simulamos? (s/n): ').strip().lower()
                    if respuesta in ('s', 'y'):
                        print('simulando...')
