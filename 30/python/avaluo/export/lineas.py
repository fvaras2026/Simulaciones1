#!/usr/bin/env python3

import argparse

from bd import bd_connection
from . import config
from . import corrige_sep_descimales

_SQL_AVALUO_LINEAS = '''
select 'DR',
       'cod comuna actual',
       'comuna actual',
       'manzana',
       'predio',
       'rol CNP',
       'tipo predio',
       'area homogenea',
       'piso maximo catastro',
       'piso maximo corregido',
       'tipo linea',
       'num linea',
       'factor pisos',
       'avaluo'
union all
select *
  from (
select c.cod_direccion_regional,
       c.codigo,
       c.nombre,
       p.manzana,
       p.num_predio,
       p.rol,
       p.tipo tipo_predio,
       coalesce(ls.cod_ah, '') cod_ah,
       coalesce(p.piso_maximo, '') piso_maximo_catastro,
       coalesce(pm.piso_maximo, '') piso_maximo_corregido,
       ls.tipo tipo_linea,
       ls.num_linea,
       coalesce(lc.factor_construccion_altura, 1),
       a.avaluo
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = s.id_catastro 
       and pm.rol = p.rol
  join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = p.rol
  left join av30_simulacion.linea_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
       and a.tipo = ls.tipo
       and a.num_linea = ls.num_linea
  left join av30_simulacion.linea_construccion lc
        on lc.id_proceso = s.id_avaluo 
       and lc.rol = p.rol
       and lc.num_linea = ls.num_linea
 where s.eac = '{eac}'
   and s.simulacion = {simulacion}
 order by 1, 2, 3, 4
 ) t
  into outfile '{dir_export}/{archivo}' 
fields terminated by ';' 
lines terminated by '\n';
'''

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    parser.add_argument('simulaciones', type=int, nargs='+')
    args = parser.parse_args()

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            for simulacion in args.simulaciones:
                archivo=f'lineas_{simulacion}.csv'
                sql = _SQL_AVALUO_LINEAS.format(
                    eac=config.EAC,
                    simulacion=simulacion,
                    dir_export=config.DIR_EXPORT,
                    archivo=archivo,
                )   

                cursor.execute(sql)
                
                archivo = f'{config.DIR_EXPORT}/{archivo}'
                corrige_sep_descimales.corrige_sep_descimales(
                    ruta_archivo=archivo,
                    antiguo='.',
                    nuevo=','
                )
                print(f'Archivo generado: {archivo}')
