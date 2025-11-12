#!/usr/bin/env python3

import argparse

from . import config
from . import sql_valor_terreno
from bd import bd_connection
from proceso.crea_param_compuesto import crea_param_compuesto

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='import valores terreno')
    
    parser.add_argument('archivo', 
                        type=str, 
                        metavar='ARCHIVO', 
                        help='archivo con valores de terreno (en carpeta MySQL)')

    parser.add_argument('-m',
                        dest='moneda_montos',
                        type=int,
                        metavar='MONEDA_MONTOS',
                        default=config.MONEDA_MONTOS,
                        help='moneda de los valores')

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    archivo = f'{config.CARPETA_IMPORT}/{args.archivo}'
    print(f'cargando archivo {archivo} ...')

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            id_param = crea_param_compuesto(nombre='valor_terreno', moneda_montos=args.moneda_montos)
            print(f'param compuesto creado: {id_param}')

            cursor.execute(sql_valor_terreno.SQL_VALOR_TERRENO_LOAD.format(archivo=archivo, id_param=id_param))
            connection.commit()
            print('valores terreno insertados en av30_param_terreno.valor_terreno')
