import busy_cursor
import reav_config
import win_main

from bd import dao_export_simulacion
from exportador import Exportador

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

    '''
    # antiguo
    dao_export_simulacion.export_maebcm(   cursor, reav_config, simulacion, log=win_main.tkprintln)
    dao_export_simulacion.export_maecontot(cursor, reav_config, simulacion, log=win_main.tkprintln)
    dao_export_simulacion.export_maelinpre(cursor, reav_config, simulacion, log=win_main.tkprintln)
    dao_export_simulacion.export_maepreeac(cursor, reav_config, simulacion, log=win_main.tkprintln)
    dao_export_simulacion.export_simlinpre(cursor, reav_config, simulacion, log=win_main.tkprintln)
    dao_export_simulacion.export_simpreeac(cursor, reav_config, simulacion, log=win_main.tkprintln)
    '''

def crea_exportador_sim(simulaciones, log=win_main.tkprintln):
    return Exportador(reav_config.dir_export_sim, simulaciones, crea_carpeta_simulacion=True, log=log)

def exporta_sim_maebcm(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_simulacion.SQL_EXPORT_MAEBCM, 'maebcm.csv')

def exporta_sim_maecontot(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_simulacion.SQL_EXPORT_MAECONTOT, 'maecontot.csv')

def exporta_sim_maelinpre(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_simulacion.SQL_EXPORT_MAELINPRE, 'maelinpre.csv')

def exporta_sim_maepreeac(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_simulacion.SQL_EXPORT_MAEPREEAC, 'maepreeac.csv')

def exporta_sim_simlinpre(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_simulacion.SQL_EXPORT_SIMLINPRE, 'simlinpre.csv')

def exporta_sim_simpreeac(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sim(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_simulacion.SQL_EXPORT_SIMPREEAC, 'simpreeac.csv')


if __name__ == '__main__':
    from bd.bd_connection import get_connection
    with get_connection() as connection:
        with connection.cursor() as cursor:
            # _procesa_sql(cursor, dao_export_simulacion._SQL_EXPORT_MAECONTOT, 1, 'maecontot.csv', log=print)
            # dao_export_simulacion.export_simpreeac(cursor, reav_config, 1)
            exporta_sim_maebcm(cursor, 9, log=print)
