#!/usr/bin/env python3

import argparse

from tabulate import tabulate

from bd_connection import get_connection

_EAC = '19'

_SQL_SELECT_PARAM_PROCESO = '''
select id,
       nombre,
       eac,
       ano_proceso,
       ano_depreciacion,
       moneda_simulacion,
       factor_terreno,
       factor_construccion,
       monto_exencion,
       -- monto_tasa_baja,
       -- exencion_plenos_derechos,
       -- cuota_base_minima,
       -- cuota_vigente_minima,
       es_simulacion0,
       usa_datos_catastro,
       usa_factor_altura,
       usa_condicion_especial_construccion,
       calcula_factor_frente_fondo,
       usa_factor_guia_terreno,
       usa_valores_indicados
  from av30_proceso.param_proceso
 where eac = %s 
 order by id desc
 limit 10
 '''

_HEADERS_PARAM_PROCESO = [
    'id',
    'nombre',
    'eac',
    'año proc',
    'año depr',
    'mda sim',
    'f ter',
    'f cns',
    '$ exencion',
    # 'm tasa baja',
    # 'exencion PD',
    # 'cta base min',
    # 'cta vgte min',
    'sim 0?',
    'catastro?',
    'CAL?', # coef altura
    'CCE?', # coef condicion especial construccion
    'CCO?', # coef comercial
    'CFF?', # coef frente fondo
    'CGT?', # coef guia terreno
    'VIN?', # valores indicados
]

def print_param_procesos(cursor, args):
    cursor.execute(_SQL_SELECT_PARAM_PROCESO, [args.eac])
    # print(tabulate(cursor.fetchall(), headers = [desc[0] for desc in cursor.description]))
    rows = [list(r) for r in cursor.fetchall()]
    for row in rows:
        row[8] = str(row[8])
    print(tabulate(rows, headers = _HEADERS_PARAM_PROCESO))

_SQL_SELECT_PROCESOS = '''
select s.id,
       s.simulacion,
       s.id_param_proceso,
       pp.nombre,
       s.id_conjunto_predios,
       id_param_factor_altura,
       id_param_factor_comercial,
       id_param_factor_construccion,
       id_param_factor_depreciacion,
       id_param_factor_frente_fondo,
       id_param_factor_pisos,
       id_param_factor_superficie,
       id_param_valor_terreno,
       id_param_valor_construccion
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso
 where s.eac = %s
   and s.simulacion >= 0
 order by s.simulacion desc
 limit 10
''' 

_HEADERS_PROCESOS = [
    'id',
    'sim',
    'id param',
    'id predios',
    'p CAL',
    'p CCM',
    'p CCN',
    'p CDE',
    'p CFF',
    'p CPI',
    'p CSU',
    'p VTE',
    'p VCO',
]

def print_procesos(cursor, args):
    cursor.execute(_SQL_SELECT_PROCESOS, [args.eac])
    print(tabulate(cursor.fetchall(), headers = _HEADERS_PROCESOS))

_SQL_ULTIMO_PARAM_PROCESO_USADO = '''
select pp.id,
       pp.nombre,
       pp.eac,
       pp.ano_proceso,
       pp.ano_depreciacion,
       pp.moneda_simulacion,
       pp.factor_terreno,
       pp.factor_construccion,
       pp.monto_exencion,
       -- pp.monto_tasa_baja,
       -- pp.exencion_plenos_derechos,
       -- pp.cuota_base_minima,
       -- pp.cuota_vigente_minima,
       pp.es_simulacion0,
       pp.usa_datos_catastro,
       pp.usa_factor_altura,
       pp.usa_condicion_especial_construccion,
       pp.calcula_factor_frente_fondo,
       pp.usa_factor_guia_terreno,
       pp.usa_valores_indicados
  from av30_proceso.proceso s
  join av30_proceso.param_proceso pp
        on pp.id = s.id_param_proceso 
 where s.eac = %s
   and s.simulacion < 1000
 order by s.simulacion desc
 limit 1
'''

_HEADERS_ULTIMO_PARAM_PROCESO_USADO = [
    'id',
    'nombre',
    'eac',
    'año proc',
    'año depr',
    'mda sim',
    'f ter',
    'f cns',
    '$ exencion',
    # 'm tasa baja',
    # 'exencion PD',
    # 'cta base min',
    # 'cta vgte min',
    'sim 0?',
    'catastro?',
    'CAL?', # coef altura
    'CCE?', # coef condicion especial construccion
    'CCO?', # coef comercial
    'CFF?', # coef frente fondo
    'CGT?', # coef guia terreno
    'VIN?', # valores indicados
]

def print_param_ultima_simulacion(cursor, args):
    print('parámetros última simulación')
    cursor.execute(_SQL_ULTIMO_PARAM_PROCESO_USADO, [args.eac])
    rows = [list(r) for r in cursor.fetchall()]
    for row in rows:
        row[8] = str(row[8])
    print(tabulate(rows, headers = _HEADERS_ULTIMO_PARAM_PROCESO_USADO))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='simulaciones')
    parser.add_argument('-e, --eac',   
                        dest='eac',   
                        type=int, 
                        default=_EAC,
                        help="EAC (default: '19')")
    parser.add_argument('-p, --print', 
                        dest='print', 
                        type=lambda s: s.lower(), 
                        choices=['param', 'proc'])
    parser.add_argument('-x, --exec',  
                        dest='exec',  
                        action=argparse.BooleanOptionalAction)
    parser.set_defaults(exec=False)
    args = parser.parse_args()

    with get_connection() as connection:
        with connection.cursor() as cursor:
            if args.print:
                if args.print == 'param':
                    print_param_procesos(cursor, args)
                elif args.print == 'proc':
                    print_procesos(cursor, args)
            else:
                if not args.exec:
                    # se muestra parametros con que se procesaria,
                    # con modificaciones indicadas si hay
                    print_param_ultima_simulacion(cursor, args)
                
                if args.exec:
                    # se crea un proceso, eventualmente tambien un param proceso,
                    # se muestran, se pide confirmacion antes de ejecutar
                    respuesta = input('¿simulamos? (s/n): ').strip().lower()
                    if respuesta in ('s', 'y'):
                        print('simulando...')
