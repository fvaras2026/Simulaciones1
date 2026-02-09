import threading

from bd import bd_connection
from . import reav_config
from .dao import dao_export_stroll
from .exportador import Exportador

def crea_exportador_sas(simulacion):
    return Exportador(reav_config.dir_export_sas, simulacion, log=print)

def exporta_str_predios(simulacion):
    exportador = crea_exportador_sas(simulacion)
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_stroll.SQL_EXPORT_PREDIOS, 'predios_st.csv')

def exporta_str_muestras(simulacion):
    exportador = crea_exportador_sas(simulacion)
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            exportador.exporta_archivo(cursor, dao_export_stroll.SQL_EXPORT_MUESTRAS, 'muestras_st.csv')

if __name__ == '__main__':
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument('simulacion', type=int, nargs='+')
    parser.add_argument('-p', '--predios',  action='store_true', help='predios_st.csv')
    parser.add_argument('-m', '--muestras', action='store_true', help='muestras_st.csv')
    args = parser.parse_args()
    if (not (args.predios or args.muestras)):
        args.predios = True
        args.muestras = True
    print(args)

    reav_config.set_data()

    if args.predios:
        esp = threading.Thread(target=exporta_str_predios, args=(args.simulacion)) # archivo de predios
        esp.start()

    if args.muestras:
        esm = threading.Thread(target=exporta_str_muestras, args=(args.simulacion)) # archivo de muestras
        esm.start()
