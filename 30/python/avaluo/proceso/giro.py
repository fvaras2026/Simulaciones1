#!/usr/bin/env python3

import argparse
import time

from .procesa_simulacion import procesa_simulacion

_EAC = '19'

if __name__ == '__main__':
    start = time.perf_counter()

    parser = argparse.ArgumentParser(description='giro')
    
    # TODO: faltan parametros: monto_cambio_tasa, monto_exencion_vigente, monto_cambio_tasa_vigente,
    #                          tasa1, tasa2, ver si las tasas van a param_proceso o a proceso,
    #                          tal vez diferentes tasas, unas a param_proceso, otras a proceso

    parser.add_argument('-a, --ano_proceso',
                        dest='ano_proceso',
                        type=int,
                        metavar='AÑO',
                        help=('establece año de procesamiento, usado para calcular la depreciación,'
                              ' y para determinar el vencimiento de exenciones en simulaciones de tipo 0'))

    parser.add_argument('--comuna',
                        dest='cod_comuna',
                        type=str,
                        metavar='COD_COMUNA',
                        help='comuna a procesar')

    parser.add_argument('--cp',
                        dest='id_conjunto_predios',
                        type=str,
                        metavar='ID_CONJUNTO_PREDIOS',
                        help='id conjunto de predios a procesar')

    parser.add_argument('-e, --eac',
                        dest='eac',
                        type=int,
                        default=_EAC,
                        help='establece EAC interno (default: 19) (pendiente reemplazar por EAC negocio)')

    parser.add_argument('-r, --rol',
                        dest='rol',
                        type=str,
                        metavar='ROL_CNP',
                        help='rol a procesar')

    parser.add_argument('-s, --simulacion',
                        dest='simulacion',
                        type=int,
                        metavar='SIM',
                        help='indica la simulación a usar como base')

    parser.add_argument('--tasa_h1',
                        dest='tasa_baja',
                        type=float,
                        metavar='TASA_HABITACIONAL_1',
                        help='tasa habitacional tramo 1')

    parser.add_argument('--tasa_h2',
                        dest='tasa',
                        type=float,
                        metavar='TASA_HABITACIONAL_2',
                        help='tasa habitacional tramo 2')

    parser.add_argument('-v, --verbose',
                        dest='io',
                        action=argparse.BooleanOptionalAction,
                        help='indica interacción con el usuario')

    args = vars(parser.parse_args())

    # procesa_simulacion(**args)

    end = time.perf_counter()

    if args['io']:
        print(f"duración: {end - start:.6f} seconds")
