#!/usr/bin/env python3

import argparse

from bd import bd_connection
from .print_sql import exec_print_sql

_SQL_SELECT_TAREAS = '''
select t.id,
       t.id_proceso,
       s.simulacion,
       dr.nombre,
       t.cod_comuna,
       c.nombre,
       t.tarea,
       left(t.inicio, 23) inicio,
       left(t.fin, 23) fin,
       round(t.duracion / 1000) duracion
  from avaluo30.tarea t
  join av30_proceso.proceso s 
        on s.id = t.id_proceso
  left join av30_general.comuna c
        on c.codigo = t.cod_comuna
  left join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional
 order by t.id desc
 limit {num_tareas}
''' 

_HEADERS_TAREAS = [
    'tarea',
    'proc',
    'sim',
    'direccion regional',
    'cod comuna',
    'comuna',
    'tarea',
    'inicio',
    'fin',
    'duracion (s)'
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
