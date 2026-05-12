#!/usr/bin/env python3

import argparse

from . import config
from bd import bd_connection
from proceso.crea_param_compuesto import crea_param_compuesto

def import_predio_nacional(archivo='BBRR_PREDIO_NACIONAL.csv'):
    print(f'cargando archivo {archivo} ...')

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            # truncate
            # cursor.execute(sql_factor_construccion_altura.SQL_FACTOR_CONSTRUCCION_ALTURA_LOAD.format(archivo=archivo, id_param=id_param))
            connection.commit()
            print('predios nacionales insertados en av30_catastro.predio_ext')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='import ')
    
    parser.add_argument('-a, --archivo',
                        dest='archivo', 
                        type=str, 
                        metavar='ARCHIVO', 
                        help='archivo con predios nacionales (en carpeta MySQL)',
                        default='BBRR_PREDIO_NACIONAL.csv')

    args = parser.parse_args()
    import_predio_nacional(archivo=f'{config.CARPETA_IMPORT}/{args.archivo}')
