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
       'avaluo total vigente',
       'avaluo terreno simulacion',
       'avaluo construccion simulacion',
       'avaluo bc terreno simulacion',
       'avaluo bc construccion simulacion',
       'avaluo global simulacion',
       'avaluo total simulacion',
       'avaluo total simulacion (UF)',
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
       coalesce(pm.piso_maximo, 0) piso_maximo,
       round(p.avaluo * coalesce(ipc.factor_actualizacion, 1)) avaluo_vigente,       
       coalesce(a.avaluo_terreno, 0) avaluo_terreno,
       coalesce(a.avaluo_construccion, 0) avaluo_construccion,
       coalesce(a.avaluo_bienes_comunes_terreno, 0) avaluo_bc_terreno,
       coalesce(a.avaluo_bienes_comunes_construccion, 0) avaluo_bc_construccion,
       coalesce(a.avaluo_global, 0) avaluo_global,
       a.avaluo avaluo_simulacion,
       round(a.avaluo / uf.valor, 4) avaluo_simulacion_uf,
       m.valor avaluo_muestra,
       round(round(a.avaluo / uf.valor, 4) / m.valor , 2) avaluo_sim_vs_muestra
  from av30_proceso.proceso s
  join av30_proceso.eac eac
        on eac.eac = s.eac 
  join av30_catastro.predio p
        on p.id_catastro = s.id_catastro 
  join av30_proceso.eac eab
        on eab.eac = p.eac_base 
  join av30_general.comuna c
        on c.codigo = p.cod_comuna 
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id_avaluo 
       and a.rol = p.rol
  join av30_muestras.muestra m 
        on m.rol = p.rol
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
  left join avaluo30.lineas_terreno_sin_avaluo st
        on st.rol = p.rol
 where s.eac = '{eac}'
   and s.simulacion = {simulacion}
   and p.avaluo is not null
   and a.avaluo is not null
   and m.valor > 0
   and st.rol is null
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
