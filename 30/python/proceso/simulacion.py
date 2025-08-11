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
    for row in rows:
        for col in indices_decimal2int_columns:
            row[col] = int(row[col])
    print(tabulate(rows, headers=headers))

    if len(rows) == 1:
        return dict(zip(column_names, rows[0]))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    parser.add_argument('-e, --eac',   
                        dest='eac',   
                        type=int, 
                        default=_EAC,
                        help="EAC (default: '19')")
    parser.add_argument('-c, --coef_construccion',   
                        dest='coef_construccion',   
                        type=float, 
                        metavar='coef_construccion')
    parser.add_argument('-m, --id_param_proceso',   
                        dest='id_param_proceso',   
                        type=int, 
                        metavar='id_param_proceso')
    parser.add_argument('-p, --print', 
                        dest='print', 
                        type=lambda s: s.lower(), 
                        choices=['param', 'proc'])
    parser.add_argument('-s, --id_simulacion',   
                        dest='id_simulacion',   
                        type=int, 
                        metavar='id_simulacion')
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
                    elif args.id_simulacion:
                        # pendiente tomar los param_proceso de la simulacion indicada
                        pass
                    else:
                        print('parámetros proceso: última simulación:')
                        param_proceso = exec_print_sql(cursor, 
                                       sql_param_proceso.SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO, 
                                       args=[args.eac], 
                                       headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                
                    # modificaciones:
                    if args.coef_terreno:
                        param_proceso['factor_terreno'] = args.coef_terreno

                    if args.coef_construccion:
                        param_proceso['factor_construccion'] = args.coef_construccion
                    
                    print(param_proceso)

                if args.exec:
                    # se crea un proceso, eventualmente tambien un param proceso,
                    # se muestran, se pide confirmacion antes de ejecutar
                    respuesta = input('¿simulamos? (s/n): ').strip().lower()
                    if respuesta in ('s', 'y'):
                        print('simulando...')
