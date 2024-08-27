import busy_cursor
import reav_config
import win_main

from bd import dao_export_simulacion

def exporta_sim(cursor, simulacion):
    win_main.tkprintln(f'Exportando archivos de simulación en carpeta {reav_config.dir_export_sim}...')
    with busy_cursor.BusyCursor():
        # archivo con avaluo y contribuciones
        dao_export_simulacion.export_maebcm(   cursor, reav_config, simulacion, log=win_main.tkprintln)
        dao_export_simulacion.export_maecontot(cursor, reav_config, simulacion, log=win_main.tkprintln)
        dao_export_simulacion.export_maelinpre(cursor, reav_config, simulacion, log=win_main.tkprintln)
        dao_export_simulacion.export_maepreeac(cursor, reav_config, simulacion, log=win_main.tkprintln)
        dao_export_simulacion.export_simlinpre(cursor, reav_config, simulacion, log=win_main.tkprintln)
        dao_export_simulacion.export_simpreeac(cursor, reav_config, simulacion, log=win_main.tkprintln)

    win_main.tkprintln(f'Archivos de simulación generados en carpeta {reav_config.dir_export_sim}')


if __name__ == '__main__':
    from bd.bd_connection import get_connection
    with get_connection() as connection:
        with connection.cursor() as cursor:
            # _procesa_sql(cursor, dao_export_simulacion._SQL_EXPORT_MAECONTOT, 1, 'maecontot.csv', log=print)
            dao_export_simulacion.export_simpreeac(cursor, reav_config, 1)