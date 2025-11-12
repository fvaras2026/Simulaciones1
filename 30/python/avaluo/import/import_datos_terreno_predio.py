#!/usr/bin/env python3

import argparse

from . import config
from . import sql_datos_terreno_predio
from bd import bd_connection
from proceso.corrige_predios_cartografia import corrige_datos_terreno_predio_con_cartografia
from proceso.crea_param_compuesto import crea_param_compuesto

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='import datos terreno predio')
    
    parser.add_argument('archivo', type=str, metavar='ARCHIVO', help='archivo con datos de terreno para predios (en carpeta MySQL)')
    parser.add_argument('-c', dest='corrige_predios_cartografia', action='store_true', help='solicita correccion de datos segun cartografia')

    parser.set_defaults(exec=False)
    args = parser.parse_args()

    archivo = f'{config.CARPETA_IMPORT}/{args.archivo}'
    print(f'cargando archivo {archivo} ...')

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            # cursor.execute('truncate table av30_stage.datos_terreno_predio')
            # cursor.execute(sql_datos_terreno_predio.SQL_DATOS_TERRENO_PREDIO_LOAD.format(archivo=archivo))
            connection.commit()
            print('archivo cargado en av30_stage.datos_terreno_predio')

            id_param = crea_param_compuesto(nombre='datos_terreno_predio')
            print(f'param compuesto creado: {id_param}')

            cursor.execute(sql_datos_terreno_predio.SQL_DATOS_TERRENO_PREDIO_INSERT_PARAM.format(eac=config.EAC), (id_param,))
            connection.commit()
            print('datos terreno predio insertados en av30_param_terreno.datos_terreno_predio')

    if args.corrige_predios_cartografia:
        id_param_datos_creado = corrige_datos_terreno_predio_con_cartografia(id_param)
        print('param datos terreno predio corregido con cartografia, id_param:', id_param_datos_creado)
