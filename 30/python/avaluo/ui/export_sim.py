from . import busy_cursor
from . import reav_config
from . import win_main
from .dao import dao_export_sim
from .exportador import Exportador

def exporta_sim(cursor, simulacion, log=win_main.tkprintln):
    log(f'Exportando archivos de simulación en carpeta {reav_config.dir_export_sim}...')
    with busy_cursor.BusyCursor():
        _do_exporta_sim(cursor, simulacion, log=log)

    log(f'Archivos de simulación generados en carpeta {reav_config.dir_export_sim}')

def _do_exporta_sim(cursor, simulacion, log=win_main.tkprintln):
    # archivos con avaluo y contribuciones
    exportador = crea_exportador_sim(simulacion, log=log)
    exporta_sim_maebcm(   cursor, simulacion, exportador, log) # archivo de bienes comunes
    exporta_sim_maecontot(cursor, simulacion, exportador, log) # archivo de contribuciones
    exporta_sim_maelinpre(cursor, simulacion, exportador, log) # archivo de lineas vigente
    exporta_sim_maepreeac(cursor, simulacion, exportador, log) # archivo de predios vigente
    exporta_sim_simlinpre(cursor, simulacion, exportador, log) # archivo de lineas simulacion
    exporta_sim_simpreeac(cursor, simulacion, exportador, log) # archivo de predios simulacion

def crea_exportador_sim(simulacion, log=win_main.tkprintln):
    return Exportador(reav_config.dir_export_sim, simulacion, crea_carpeta_simulacion=True, log=log)

def exporta_sim_maebcm(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_sim.SQL_EXPORT_MAEBCM, 'maebcm.csv')

def exporta_sim_maecontot(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sim.SQL_EXPORT_MAECONTOT, 'maecontot.csv')

def exporta_sim_maelinpre(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sim.SQL_EXPORT_MAELINPRE, 'maelinpre.csv')

def exporta_sim_maepreeac(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sim.SQL_EXPORT_MAEPREEAC, 'maepreeac.csv')

def exporta_sim_simlinpre(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sim.SQL_EXPORT_SIMLINPRE, 'simlinpre.csv')

def exporta_sim_simpreeac(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sim.SQL_EXPORT_SIMPREEAC, 'simpreeac.csv')


if __name__ == '__main__':
    import sys
    from bd.bd_connection import get_connection

    try:
        simulacion = int(sys.argv[1])
    except:
        print(f'uso: python {sys.argv[0]} <simulación> [archivo1, archivo2, ...]')

    archivos = sys.argv[2:]

    print('simulación:', simulacion)
    print('archivos:', archivos)

    reav_config.set_data()

    with get_connection() as connection:
        with connection.cursor() as cursor:
            if (archivos):
                exportador = crea_exportador_sim(simulacion, log=print)
                for archivo in archivos:
                    match archivo:
                        case 'maebcm':
                            exporta_sim_maebcm(cursor, simulacion, exportador, log=print)
                        case 'maecontot':
                            exporta_sim_maecontot(cursor, simulacion, exportador, log=print)
                        case 'maelinpre':
                            exporta_sim_maelinpre(cursor, simulacion, exportador, log=print)
                        case 'maepreeac':
                            exporta_sim_maepreeac(cursor, simulacion, exportador, log=print)
                        case 'simlinpre':
                            exporta_sim_simlinpre(cursor, simulacion, exportador, log=print)
                        case 'simpreeac':
                            exporta_sim_simpreeac(cursor, simulacion, exportador, log=print)
                        case _:
                            print(f'archivo {archivo} inválido')
            else:
                _do_exporta_sim(cursor, simulacion, log=print)
