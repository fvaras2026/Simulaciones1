#!/usr/bin/env python3

import argparse
import time

from bd import bd_connection
from .sql_procesos import select_ultima_simulacion

_EAC = '17'

if __name__ == '__main__':
    start = time.perf_counter()

    parser = argparse.ArgumentParser(description='elimina simulacion')
    
    parser.add_argument('-e, --eac',
                        dest='eac',
                        type=int,
                        default=_EAC,
                        help='establece EAC interno (default: 17)')

    parser.add_argument('-s, --simulacion',
                        dest='simulacion',
                        type=int,
                        metavar='SIM',
                        help='indica la simulación a eliminar (si no se indica, programa propone la ultima)')

    args = vars(parser.parse_args())
    eac = args['eac']
    simulacion = args['simulacion']

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            if simulacion is None:
                simulacion = int(select_ultima_simulacion(cursor, eac))
    
            continuar = input(f'¿desea eliminar simulacion {simulacion} de EAC {eac}? (s/n)').strip().lower()
            if continuar == 's':
                print(f'eliminando simulacion {simulacion} de EAC {eac}...')
                cursor.callproc('avaluo30.delete_proceso_todo', [eac, simulacion])
            connection.commit()

    end = time.perf_counter()
    print(f"duración: {end - start:.6f} segundos")
