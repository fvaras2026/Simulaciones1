#!/usr/bin/env python3

import argparse

from . import config
from . import sql_factor_construccion_altura
from bd import bd_connection
from proceso.crea_param_compuesto import crea_param_compuesto

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='import ')
    
    parser.add_argument('archivo', 
                        type=str, 
                        metavar='ARCHIVO', 
                        help='archivo con factor de construccion en altura(en carpeta MySQL)')

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    archivo = f'{config.CARPETA_IMPORT}/{args.archivo}'
    print(f'cargando archivo {archivo} ...')

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            id_param = crea_param_compuesto(nombre='factor_construccion_altura')
            print(f'param compuesto creado: {id_param}')

            cursor.execute(sql_factor_construccion_altura.SQL_FACTOR_CONSTRUCCION_ALTURA_LOAD.format(archivo=archivo, id_param=id_param))
            connection.commit()
            print('coeficientes de construccion en altura insertados en av30_param_construccion.factor_construccion_altura')
