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
    
    parser.add_argument('-n, --nombre',
                        dest='nombre',
                        type=lambda s: s.lower(),
                        choices=['datos_terreno_linea', 
                                 'datos_terreno_predio', 
                                 'valor_terreno',
                                 ],
                        help='nombre del parámetro compuesto a crear')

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

    args = vars(parser.parse_args())

    id = crea_param_compuesto(**args)
    print('id param compuesto creado:', id)
