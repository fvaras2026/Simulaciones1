#!/usr/bin/env python3

import argparse
import time

from bd import bd_connection
from .proceso_optimizacion import procesa_optimizacion

if __name__ == '__main__':
    start = time.perf_counter()

    parser = argparse.ArgumentParser(description='optimizacion de coeficiente de construcción en altura')
    
    parser.add_argument('-d, --descripcion',
                        dest='descripcion',
                        type=str,
                        metavar='DESCRIPCION',
                        help='descripción de la optimización')

    parser.add_argument('-i, --num_iteraciones',
                        dest='num_iteraciones',
                        type=int,
                        metavar='ITERACIONES',
                        help='número de iteraciones para la optimización',
                        default=100)

    parser.add_argument('-p, --id_conjunto_predios',
                        dest='id_conjunto_predios',
                        type=int,
                        metavar='ID_CONJUNTO_PREDIOS',
                        help='conjunto de predios a usar',
                        required=True)

    parser.add_argument('-s, --simulacion',
                        dest='simulacion',
                        type=int,
                        metavar='SIM',
                        help='simulación a usar como base',
                        required=True)

    args = vars(parser.parse_args())

    print(args)

    procesa_optimizacion(**args)

    end = time.perf_counter()

    print(f"duración: {end - start:.6f} segundos")
