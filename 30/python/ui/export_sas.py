import busy_cursor
from exportador import Exportador
import reav_config
import threading
import win_main

from bd import dao_export_sas
from bd.bd_connection import get_connection

def exporta_a_sas(simulaciones, log=win_main.tkprintln):
    log(f'Exportando archivos para SAS en carpeta {reav_config.dir_export_sas}...')
    with busy_cursor.BusyCursor():
        _do_exporta_a_sas(simulaciones, log=log)
    log(f'Archivos para SAS generados en carpeta {reav_config.dir_export_sas}')

def crea_exportador_sas(simulaciones, log=win_main.tkprintln):
    return Exportador(reav_config.dir_export_sas, simulaciones, log=log)

def exporta_sas_simulaciones(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_SIMULACIONES, 'simulaciones.csv')

def exporta_sas_predios(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_PREDIOS, 'predios.csv')

def exporta_sas_lineas(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_LINEAS, 'lineas.csv')

def exporta_sas_predios_vig_sim(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_PREDIOS_VIGENTES_SIMULACION, 'predios_vig_sim.csv')

def exporta_sas_lineas_vig_sim(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_LINEAS_VIGENTES_SIMULACION, 'lineas_vig_sim.csv')

def _do_exporta_a_sas(simulaciones, log=win_main.tkprintln):
    ess   = threading.Thread(target=exporta_sas_simulaciones,    args=(simulaciones, log)) # archivo de simulaciones
    esp   = threading.Thread(target=exporta_sas_predios,         args=(simulaciones, log)) # archivo de predios
    esl   = threading.Thread(target=exporta_sas_lineas,          args=(simulaciones, log)) # archivo de lineas
    # espvs = threading.Thread(target=exporta_sas_predios_vig_sim, args=(simulaciones, log)) # archivo de predios vigente/simulacion
    # eslvs = threading.Thread(target=exporta_sas_lineas_vig_sim,  args=(simulaciones, log)) # archivo de lineas vigente/simulacion

    ess.start()
    esp.start()
    esl.start()
    # espvs.start()
    # eslvs.start()

    '''
    # version antigua
    # archivo de simulaciones
    _procesa_sql(cursor, 
                 dao_export_sas.SQL_EXPORT_SAS_SIMULACIONES, 
                 simulaciones, 
                 'simulaciones.csv',
                 log=log)

    # archivo de predios
    _procesa_sql(cursor, 
                 dao_export_sas.SQL_EXPORT_SAS_PREDIOS, 
                 simulaciones, 
                 'predios.csv',
                 log=log)

    # archivo de lineas
    _procesa_sql(cursor, 
                 dao_export_sas.SQL_EXPORT_SAS_LINEAS, 
                 simulaciones, 
                 'lineas.csv',
                 log=log)

    # archivo de predios vig sim
    _procesa_sql(cursor, 
                 dao_export_sas.SQL_EXPORT_SAS_PREDIOS_VIGENTES_SIMULACION, 
                 simulaciones, 
                 'predios_vig_sim.csv',
                 log=log)

    # archivo de lineas vig sim (pendiente)
    _procesa_sql(cursor, 
                 dao_export_sas.SQL_EXPORT_SAS_LINEAS_VIGENTES_SIMULACION, 
                 simulaciones, 
                 'lineas_vig_sim.csv',
                 log=log)
    '''


'''
# version antigua
def _procesa_sql(cursor, sql, simulaciones, archivo, log=win_main.tkprintln):
    log(f'Exportando archivo {archivo}...')

    pathlib.Path('/'.join([reav_config.dir_export_sas, archivo])).unlink(missing_ok=True)

    kwargs = {}
    if '{directorio}' in sql:
        # param directorio, reemplaza param configurado por vista desde servidor MySQL
        kwargs['directorio'] = reav_config.dir_export_sas.replace(
                                                reav_config.dir_servidor, 
                                                reav_config.dir_servidor_vista_servidor)
    if '{archivo}' in sql:
        # param archivo
        kwargs['archivo'] = archivo
    if '{eac}' in sql:
        # param EAC: '18'
        kwargs['eac'] = f"'{reav_config.eac}'"        
    if '{simulaciones}' in sql:
        # param simulaciones: (60,61)
        s = '('
        sep = ''
        for sim in simulaciones:
            s += f'{sep}{sim}'
            sep = ','
        s += ')'
        kwargs['simulaciones'] = s
    sql = string.Formatter().vformat(format_string=sql, args=None, kwargs=kwargs)

    # print(sql)
    cursor.execute(sql)
'''

'''
if __name__ == '__main__':
    from bd.bd_connection import get_connection
    reav_config.set_data()
    with get_connection() as connection:
        with connection.cursor() as cursor:
            exporta_sas_lineas(cursor, [3, 4], log=print)
'''

if __name__ == '__main__':
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument('simulacion', type=int, nargs='+')
    parser.add_argument('-s', '--simulaciones',    action='store_true', help='simulaciones.csv')
    parser.add_argument('-p', '--predios',         action='store_true', help='predios.csv')
    parser.add_argument('-l', '--lineas',          action='store_true', help='lineas.csv')
    # parser.add_argument('-P', '--predios_vig_sim', action='store_true', help='predios_vig_sim.csv')
    # parser.add_argument('-L', '--lineas_vig_sim',  action='store_true', help='lineas_vig_sim.csv')
    args = parser.parse_args()
    if (not (args.simulaciones or 
             args.predios or 
             args.lineas 
             # or args.predios_vig_sim
             # or args.lineas_vig_sim
             )):
        args.simulaciones = True
        args.predios = True
        args.lineas = True
        # args.predios_vig_sim = True
        # args.lineas_vig_sim = True
    print(args)

    reav_config.set_data()

    if args.simulaciones:
        threading.Thread(target=exporta_sas_simulaciones, args=(args.simulacion,)).start()
    if args.predios:
        threading.Thread(target=exporta_sas_predios, args=(args.simulacion,)).start()
    if args.lineas:
        threading.Thread(target=exporta_sas_lineas, args=(args.simulacion,)).start()
    '''
    if args.predios_vig_sim:
        exporta_sas_predios_vig_sim(args.simulacion)
    if args.lineas_vig_sim:
        exporta_sas_lineas_vig_sim(args.simulacion)
    '''
