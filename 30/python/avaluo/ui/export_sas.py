import threading

from bd import bd_connection
from . import busy_cursor
from . import reav_config
from . import win_main
from .dao import dao_export_sas
from .exportador import Exportador

def exporta_a_sas(simulaciones, log=win_main.tkprintln):
    log(f'Exportando archivos para SAS en carpeta {reav_config.dir_export_sas}...')
    with busy_cursor.BusyCursor():
        _do_exporta_a_sas(simulaciones, log=log)
    log(f'Archivos para SAS generados en carpeta {reav_config.dir_export_sas}')

def crea_exportador_sas(simulaciones, log=win_main.tkprintln):
    return Exportador(reav_config.dir_export_sas, simulaciones, log=log)

def exporta_sas_simulaciones(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_SIMULACIONES, 'simulaciones.csv')

def exporta_sas_predios(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_PREDIOS, 'predios.csv')

def exporta_sas_lineas(simulaciones=None, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_LINEAS, 'lineas.csv')

def _do_exporta_a_sas(simulaciones, log=win_main.tkprintln):
    ess   = threading.Thread(target=exporta_sas_simulaciones,    args=(simulaciones, log)) # archivo de simulaciones
    esp   = threading.Thread(target=exporta_sas_predios,         args=(simulaciones, log)) # archivo de predios
    esl   = threading.Thread(target=exporta_sas_lineas,          args=(simulaciones, log)) # archivo de lineas

    ess.start()
    esp.start()
    esl.start()


if __name__ == '__main__':
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument('simulacion', type=int, nargs='+')
    parser.add_argument('-s', '--simulaciones',    action='store_true', help='simulaciones.csv')
    parser.add_argument('-p', '--predios',         action='store_true', help='predios.csv')
    parser.add_argument('-l', '--lineas',          action='store_true', help='lineas.csv')
    args = parser.parse_args()
    if (not (args.simulaciones or 
             args.predios or 
             args.lineas 
             )):
        args.simulaciones = True
        args.predios = True
        args.lineas = True
    print(args)

    reav_config.set_data()

    if args.simulaciones:
        threading.Thread(target=exporta_sas_simulaciones, args=(args.simulacion,)).start()
    if args.predios:
        threading.Thread(target=exporta_sas_predios, args=(args.simulacion,)).start()
    if args.lineas:
        threading.Thread(target=exporta_sas_lineas, args=(args.simulacion,)).start()
