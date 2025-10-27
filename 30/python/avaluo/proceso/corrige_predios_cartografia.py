#!/usr/bin/env python3

import argparse

from bd import bd_connection
from datetime import date

from .crea_param_compuesto import crea_param_compuesto

# se agregan los predios, reemplazado la area homogenea por la indicada en la cartografia,
# omitiendo aquellos que estan mas de una vez en ah_cartografia
SQL_INSERT_PREDIOS_BASE = '''
insert into av30_param_terreno.datos_terreno_predio(
       id_param,
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select distinct
       %(id_param_nuevo)s,
       d.rol,
       coalesce(a.ah_cartografia, d.cod_ah),
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_param_terreno.datos_terreno_predio d
  left join av30_param_terreno.ah_cartografia a
        on a.rol = d.rol
 where d.id_param = %(id_param_base)s
   and d.rol not in (select rol
                       from av30_param_terreno.ah_cartografia
                      group by rol
                     having count(*) > 1)
'''

SQL_INSERT_PREDIOS_RESTANTES = '''
insert into av30_param_terreno.datos_terreno_predio(
       id_param,
       rol,
       cod_ah,
       cod_excepcion,
       factor_excepcion,
       factor_guia_terreno
)
select distinct
       %(id_param_nuevo)s,
       d.rol,
       d.cod_ah,
       d.cod_excepcion,
       d.factor_excepcion,
       d.factor_guia_terreno
  from av30_param_terreno.datos_terreno_predio d
  left join av30_param_terreno.datos_terreno_predio d0 
        on d0.id_param = %(id_param_nuevo)s
       and d0.rol = d.rol
 where d.id_param = %(id_param_base)s
   and d0.rol is null
'''

SQL_UPDATE_PREDIOS_ROL_ACTUAL = '''
update av30_param_terreno.datos_terreno_predio d
  join av30_general.rol_cambio_comuna rcc 
        on rcc.rol_cnp = d.rol
  join av30_param_terreno.ah_cartografia a
        on a.rol = rcc.rol_actual
   set d.cod_ah = a.ah_cartografia
 where d.id_param = %(id_param_nuevo)s
'''

def corrige_datos_terreno_predio_con_cartografia(id_param_base, id_param_a_corregir):
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:

            args = {
                    'id_param_base': id_param_base,
                    'id_param_nuevo': id_param_a_corregir,
                   }
            # agregamos predios base, corrigiendo area homogenea con cartografia
            cursor.execute(SQL_INSERT_PREDIOS_BASE, args)
            # agregamos predios restantes, sin correccion (con datos originales en el catastro)
            cursor.execute(SQL_INSERT_PREDIOS_RESTANTES, args)
            # actualizamos predios que vienen con rol actual
            cursor.execute(SQL_UPDATE_PREDIOS_ROL_ACTUAL, {'id_param_nuevo': id_param_a_corregir})

            connection.commit()
    

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='crea conjunto de predios con datos corregidos segun cartografía')
    parser.add_argument( 'id_param_datos_terreno_predio',
                        type=int,
                        metavar='ID_PARAM_DATOS_TERRENO_PREDIO',
                        help='establece referencia al id_para datos_terreno_predio')
    
    args = parser.parse_args()

    id_param_datos_creado = crea_param_compuesto(nombre='datos_terreno_predio', descripcion=f'datos terreno predio de id={args.id_param_datos_terreno_predio} corregidos con cartografia')
    corrige_datos_terreno_predio_con_cartografia(args.id_param_datos_terreno_predio, id_param_datos_creado)
    print('param datos terreno predio corregido con cartografia, id_param:', id_param_datos_creado)
