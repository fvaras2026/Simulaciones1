#!/usr/bin/env python3

import argparse

from bd import bd_connection
from datetime import date

_EAC = '19'

SQL_CREA_PARAM_COMPUESTO = '''
insert into av30_proceso.param_compuesto (
       nombre,
       fecha_creacion,
       eac,
       id_ref,
       descripcion,
       tipo_moneda_montos,
       moneda_montos
) values (
       %s, 
       now(), 
       %s, 
       %s, 
       %s, 
       %s, 
       %s
);
'''

def crea_param_compuesto(nombre, eac=_EAC, id_ref=None, descripcion=None, moneda_montos=None):
    tipo_moneda_montos = None
    if moneda_montos:
        tipo_moneda_montos = '$'
    if descripcion is None:
        descripcion = f'{nombre.replace('_', ' ')}, {date.today().isoformat()}'

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            # creamos param compuesto
            cursor.execute(
                SQL_CREA_PARAM_COMPUESTO,
                (
                    nombre,
                    eac,
                    id_ref,
                    descripcion,
                    tipo_moneda_montos,
                    moneda_montos
                )
            )
            id_param_creado = cursor.lastrowid

            # activamos param compuesto creado
            cursor.callproc('avaluo30.activa_param_compuesto', (id_param_creado,))

            connection.commit()
            return id_param_creado

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='crea un registro av30_proceso.param_compuesto')
    
    parser.add_argument('-e, --eac',
                        dest='eac',
                        type=int,
                        default=_EAC,
                        help='establece EAC interno (default: 19) (pendiente reemplazar por EAC negocio)')

    parser.add_argument('-i, --id_ref',
                        dest='id_ref',
                        type=int,
                        metavar='ID_REF',
                        help='establece referencia al param compuesto indicado')

    parser.add_argument('-m, --moneda_montos',
                        dest='moneda_montos',
                        type=int,
                        metavar='MONEDA_MONTOS',
                        help='establece la moneda')

    parser.add_argument('nombre', 
                        type=str,
                        choices=['bam',                        'BAM',
                                 'coef_construccion_ml',       'CML',
                                 'dfl2',                       'DFL',
                                 'datos_terreno_linea',        'DTL',
                                 'datos_terreno_predio',       'DTP',
                                 'factor_construccion_altura', 'CCA',
                                 'sin_coef_altura',            'SCA',
                                 'sne',                        'SNE',
                                 'valor_construccion',         'VC',
                                 'valor_terreno',              'VT',
                                 ])
    args = parser.parse_args()
    if args.nombre == 'BAM':
        args.nombre = 'bam'
    if args.nombre == 'CML':
        args.nombre = 'coef_construccion_ml'
    if args.nombre == 'CCA':
        args.nombre = 'factor_construccion_altura'
    if args.nombre == 'DFL':
        args.nombre = 'dfl2'
    if args.nombre == 'DTL':
        args.nombre = 'datos_terreno_linea'
    if args.nombre == 'DTP':
        args.nombre = 'datos_terreno_predio'
    if args.nombre == 'SCA':
        args.nombre = 'sin_coef_altura'
    if args.nombre == 'SNE':
        args.nombre = 'sne'
    if args.nombre == 'VC':
        args.nombre = 'valor_construccion'
    if args.nombre == 'VT':
        args.nombre = 'valor_terreno'
    args = vars(args)
    
    id = crea_param_compuesto(**args)
    print('id param compuesto creado:', id)
