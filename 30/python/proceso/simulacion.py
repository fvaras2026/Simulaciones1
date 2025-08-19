#!/usr/bin/env python3

import argparse
import sql_param_proceso
import sql_procesos

from bd_connection import get_connection
from tabulate import tabulate

_EAC = '19'

# TODO: revisar si se estan definiendo los parametros del proceso, y si estan todos los de param_proceso
# TODO: agregar parámetros rol, comuna, nacional (default)
# TODO: agregar ejecucion!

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

    indices_int2boolean_columns = []
    for column in ['calcula_factor_frente_fondo',
                   'es_simulacion0', 
                   'usa_condicion_especial_construccion',
                   'usa_datos_catastro',
                   'usa_factor_altura',
                   'usa_factor_comercial',
                   'usa_factor_guia_terreno',
                   'usa_valores_indicados',
                   ]:
        if column in column_names:
            indices_int2boolean_columns.append(column_names.index(column))

    for row in rows:
        for col in indices_decimal2int_columns:
            row[col] = int(row[col])
        for col in indices_int2boolean_columns:
            if row[col] == 0:
                row[col] = False
            elif row[col] == 1:
                row[col] = True
    print(tabulate(rows, headers=headers))

    if len(rows) == 1:
        return dict(zip(column_names, rows[0]))

def print_param_proceso(param_proceso):
    print(tabulate(param_proceso.items(), headers=['variable', 'valor']))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    
    parser.add_argument('-a, --ano_proceso',
                        dest='ano_proceso',
                        type=int,
                        metavar='AÑO',
                        help=('establece año de procesamiento, usado para calcular la depreciación,'
                              ' y para determinar el vencimiento de exenciones en simulaciones de tipo 0'))

    parser.add_argument('-c, --coef_construccion',
                        dest='coef_construccion',
                        type=float,
                        metavar='COEF',
                        help='establece coeficiente de construcción')

    parser.add_argument('--CAL',
                        dest='usa_factor_altura',
                        action='store_true',
                        help='habilita coeficiente de altura (terreno)')
    parser.add_argument('--CAL-',
                        dest='usa_factor_altura',
                        action='store_false',
                        help='deshabilita coeficiente de altura (terreno)')
    parser.set_defaults(usa_factor_altura=None)

    parser.add_argument('--catastro',
                        dest='usa_datos_catastro',
                        action='store_true',
                        help='usa datos y coeficientes del catastro')
    parser.add_argument('--catastro-',
                        dest='usa_datos_catastro',
                        action='store_false',
                        help='usa datos de la simulación, calcula coeficientes')
    parser.set_defaults(usa_datos_catastro=None)

    parser.add_argument('--CCE',
                        dest='usa_condicion_especial_construccion',
                        action='store_true',
                        help='habilita coeficiente de condición especial (construcción)')
    parser.add_argument('--CCE-',
                        dest='usa_condicion_especial_construccion',
                        action='store_false',
                        help='deshabilita coeficiente de condición especial (construcción)')
    parser.set_defaults(usa_condicion_especial_construccion=None)

    parser.add_argument('--CCO',
                        dest='usa_factor_comercial',
                        action='store_true',
                        help='habilita coeficientes comerciales (corrector y guía) (construcción)')
    parser.add_argument('--CCO-',
                        dest='usa_factor_comercial',
                        action='store_false',
                        help='deshabilita coeficientes comerciales (corrector y guía) (construcción)')
    parser.set_defaults(usa_factor_comercial=None)

    parser.add_argument('--CFF',
                        dest='calcula_factor_frente_fondo',
                        action='store_true',
                        help='habilita coeficiente de frente fondo (terreno)')
    parser.add_argument('--CFF-',
                        dest='calcula_factor_frente_fondo',
                        action='store_false',
                        help='deshabilita coeficiente de frente fondo (terreno)')
    parser.set_defaults(calcula_factor_frente_fondo=None)

    parser.add_argument('--CGT',
                        dest='usa_factor_guia_terreno',
                        action='store_true',
                        help='habilita coeficiente guía terreno')
    parser.add_argument('--CGT-',
                        dest='usa_factor_guia_terreno',
                        action='store_false',
                        help='deshabilita coeficiente guía terreno')
    parser.set_defaults(usa_factor_guia_terreno=None)

    parser.add_argument('-d, --ano_depreciacion',
                        dest='ano_depreciacion',
                        type=int,
                        metavar='AÑO',
                        help=('establece el año para el cálculo de la depreciación'
                              ' (si no se indica,' 
                              ' se utiliza el año de procesamiento en simulaciones normales,' 
                              ' y el año del EAC base en simulaciones de tipo 0)'))

    parser.add_argument('-e, --eac',
                        dest='eac',
                        type=int,
                        default=_EAC,
                        help='establece EAC interno (default: 19) (pendiente reemplazar por EAC negocio)')

    parser.add_argument('--id_param_proceso',
                        dest='id_param_proceso',
                        type=int,
                        metavar='ID',
                        help='establece el id de la tabla param_proceso')

    parser.add_argument('--moneda_simulacion',
                        dest='moneda_simulacion',
                        type=int,
                        metavar='MONEDA',
                        help='establece la moneda de operación (cálculo de giro, ...)')

    parser.add_argument('--monto_exencion',
                        dest='monto_exencion',
                        type=int,
                        metavar='MONTO',
                        help='establece el monto de exención (habitacional o agrícola, dependiendo de la serie)')

    parser.add_argument('-p, --print',
                        dest='print',
                        type=lambda s: s.lower(),
                        choices=['param', 'proc'],
                        help='presenta los últimos procesos (proc) o param_proceso (param)')

    parser.add_argument('-s, --simulacion',
                        dest='simulacion',
                        type=int,
                        metavar='SIM',
                        help='indica la simulación a usar como base')

    parser.add_argument('--sim0',
                        dest='es_simulacion0',
                        action='store_true',
                        help='activa modo simulación 0 (usa datos del catastro, tasas de los EAC, etc.)')
    parser.add_argument('--sim0-',
                        dest='es_simulacion0',
                        action='store_false',
                        help='desactiva modo simulación 0 (opera en modo normal)')
    parser.set_defaults(es_simulacion0=None)

    parser.add_argument('-t, --coef_terreno',
                        dest='coef_terreno',
                        type=float,
                        metavar='COEF',
                        help='establece coeficiente de terreno')

    parser.add_argument('-x, --exec',
                        dest='exec',
                        action=argparse.BooleanOptionalAction,
                        help='indica que se procese la simulación')

    parser.add_argument('--VIN',
                        dest='usa_valores_indicados',
                        action='store_true',
                        help='para una simulación 0, indica que se usen los valores de terreno y construcción indicados, y no los del EAC original'
                        )
    parser.add_argument('--VIN-',
                        dest='usa_valores_indicados',
                        action='store_false',
                        help='desactiva el uso de valores indicados (para sim 0)')
    parser.set_defaults(usa_valores_indicados=None)

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    print()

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
                    elif args.simulacion is not None:
                        print(f'parámetros proceso simulación {args.simulacion}:')
                        param_proceso = exec_print_sql(cursor, 
                                       sql_param_proceso.SQL_SELECT_PARAM_PROCESO_SIMULACION, 
                                       args=[args.eac, args.simulacion], 
                                       headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                    else:
                        print('parámetros proceso: última simulación:')
                        param_proceso = exec_print_sql(cursor, 
                                       sql_param_proceso.SQL_SELECT_ULTIMO_PARAM_PROCESO_USADO, 
                                       args=[args.eac], 
                                       headers=sql_param_proceso.HEADERS_PARAM_PROCESO)
                
                    # modificaciones:
                    if args.ano_depreciacion:
                        param_proceso['ano_depreciacion'] = args.ano_depreciacion

                    if args.ano_proceso:
                        param_proceso['ano_proceso'] = args.ano_proceso
                        param_proceso['moneda_simulacion'] = args.ano_proceso * 10 + 1

                    if args.moneda_simulacion:
                        param_proceso['moneda_simulacion'] = args.moneda_simulacion

                    if args.calcula_factor_frente_fondo is not None:
                        param_proceso['calcula_factor_frente_fondo'] = args.calcula_factor_frente_fondo

                    if args.coef_construccion:
                        param_proceso['factor_construccion'] = args.coef_construccion
                    
                    if args.coef_terreno:
                        param_proceso['factor_terreno'] = args.coef_terreno

                    if args.es_simulacion0 is not None:
                        param_proceso['es_simulacion0'] = args.es_simulacion0

                    if args.monto_exencion:
                        param_proceso['monto_exencion'] = args.monto_exencion

                    if args.usa_condicion_especial_construccion is not None:
                        param_proceso['usa_condicion_especial_construccion'] = args.usa_condicion_especial_construccion

                    if args.usa_datos_catastro is not None:
                        param_proceso['usa_datos_catastro'] = args.usa_datos_catastro

                    if args.usa_factor_altura is not None:
                        param_proceso['usa_factor_altura'] = args.usa_factor_altura

                    if args.usa_factor_comercial is not None:
                        param_proceso['usa_factor_comercial'] = args.usa_factor_comercial

                    if args.usa_factor_guia_terreno is not None:
                        param_proceso['usa_factor_guia_terreno'] = args.usa_factor_guia_terreno

                    if args.usa_valores_indicados is not None:
                        param_proceso['usa_valores_indicados'] = args.usa_valores_indicados

                    print()
                    print('param_proceso a utilizar:')
                    print_param_proceso(param_proceso)

                    print()

                    if args.simulacion is not None:
                        print(f'simulación {args.simulacion}:')
                        simulacion = exec_print_sql(cursor, 
                                       sql_procesos.SQL_SELECT_SIMULACION, 
                                       args=[args.eac, args.simulacion], 
                                       headers=sql_procesos.HEADERS_PROCESOS)

                if args.exec:
                    # se crea un proceso, eventualmente tambien un param proceso,
                    # se muestran, se pide confirmacion antes de ejecutar
                    respuesta = input('¿simulamos? (s/n): ').strip().lower()
                    if respuesta in ('s', 'y'):
                        print('simulando...')
