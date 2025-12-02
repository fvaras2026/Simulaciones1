#!/usr/bin/env python3

import argparse

from bd import bd_connection
from .print_sql import exec_print_sql

_SQL_SELECT_TAREAS = '''
select id,
       id_proceso,
       cod_comuna,
       tarea,
       inicio,
       fin,
       duracion
  from avaluo30.tarea
 order by id desc
 limit {num_tareas}
''' 

_HEADERS_TAREAS = [
    'id',
    'id_proceso',
    'cod_comuna',
    'tarea',
    'inicio',
    'fin',
    'duracion'
]

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='tareas simulaciones')
    
    parser.add_argument('-n',
                        dest='num_tareas',
                        type=int,
                        default=20,
                        metavar='NUM_TAREAS',
                        help='número de tareas a mostrar')

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exec_print_sql(cursor, 
                           sql=_SQL_SELECT_TAREAS.replace('{num_tareas}', f'{args.num_tareas}'),
                           headers=_HEADERS_TAREAS)
