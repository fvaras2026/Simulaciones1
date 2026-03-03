#!/usr/bin/env python3

import argparse

from bd import bd_connection
from . import config
from . import corrige_sep_descimales

_SQL_AVALUO_PREDIOS = '''
select 'DR',
       'cod comuna actual',
       'comuna actual',
       'manzana',
       'predio',
       'rol CNP',
       'tipo predio',
       'tiene BC',
       'rol BC CNP',
       'area homogenea',
       'destino',
       'piso maximo',
       'avaluo vigente',
       'avaluo simulacion terreno',
       'avaluo simulacion construccion (ALGES)',
       'avaluo simulacion construccion (SII)',
       'avaluo simulacion construccion',
       'avaluo simulacion bienes comunes, terreno',
       'avaluo simulacion bienes comunes, construccion (ALGES)',
       'avaluo simulacion bienes comunes, construccion (SII)',
       'avaluo simulacion bienes comunes, construccion',
       'avaluo simulacion bienes comunes',
       'avaluo simulacion global',
       'avaluo simulacion total',
       'avaluo simulacion total (UF)',
       'avaluo muestra',
       'avaluo simulacion vs avaluo muestra'
union all
select *
  from (
select c.cod_direccion_regional,
       c.codigo,
       c.nombre,
       p.manzana,
       p.num_predio,
       p.rol,
       case p.tipo
           when 'RI' then 'individual'
           when 'RP' then 'padre'
           else 'otro'
       end tipo,
       coalesce(p.tiene_bien_comun, 0) tiene_bien_comun,
       case when p.tiene_bien_comun = 1 then coalesce(pt.rol_superficie_maxima, '') else '' end rol_bc,
       coalesce(ls.cod_ah, '') cod_ah,
       p.cod_destino,
       coalesce(pm.piso_maximo, '') piso_maximo,
       round(p.avaluo * coalesce(ipc.factor_actualizacion, 1)) avaluo_vigente,       
       a.avaluo_terreno,
       coalesce(pa.avaluo_alges, 0),
       coalesce(pa.avaluo_sii, 0),
       a.avaluo_construccion,
       coalesce(a.avaluo_bienes_comunes_terreno, 0),
       coalesce(pa.avaluo_alges_bc, 0),
       coalesce(pa.avaluo_sii_bc, 0),
       coalesce(a.avaluo_bienes_comunes_construccion, 0),
       coalesce(a.avaluo_bienes_comunes, 0),
       a.avaluo_global,
       a.avaluo avaluo_simulacion,
       round(a.avaluo / uf.valor, 4) avaluo_simulacion_uf,
       coalesce(m.valor, '') avaluo_muestra,
       case when m.valor > 0 
           then round(round(a.avaluo / uf.valor, 4) / m.valor , 2) 
           else ''
       end as avaluo_sim_vs_muestra
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
       and p.tipo in ('RI', 'RP')
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
       -- and c.cod_direccion_regional = '15' 
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  left join avaluo30.predio_construccion_avaluo pa
        on pa.id_proceso = s.id_avaluo 
       and pa.rol = p.rol
  left join av30_muestras.muestra m 
        on m.rol = p.rol
       and m.valor > 0
  left join av30_catastro_ext.piso_maximo pm 
        on pm.id_catastro = s.id_catastro 
       and pm.rol = p.rol
  left join av30_catastro_ext.predio_terreno pt 
        on pt.id_catastro = s.id_catastro 
       and pt.rol = p.rol 
  left join av30_simulacion.linea ls
        on ls.id_proceso = s.id_avaluo 
       and ls.rol = pt.rol_superficie_maxima 
       and ls.tipo_terreno = 1
       and ls.num_linea = pt.num_linea_superficie_maxima 
  left join av30_general.cambio_moneda ipc
        on ipc.moneda1 = eab.moneda 
       and ipc.moneda2 = eac.moneda 
  join av30_general.uf uf 
        on uf.semestre = eac.moneda
 where s.eac = '{eac}'
   and s.simulacion = {simulacion}
   and p.avaluo is not null
   and a.avaluo is not null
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
                archivo=f'sim{simulacion}.csv'
                sql = _SQL_AVALUO_PREDIOS.format(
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
