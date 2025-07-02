import busy_cursor
from exportador import Exportador
import reav_config
import win_main

from bd import dao_export_sas

def exporta_a_sas(cursor, simulaciones, log=win_main.tkprintln):
    log(f'Exportando archivos para SAS en carpeta {reav_config.dir_export_sas}...')
    with busy_cursor.BusyCursor():
        _do_exporta_a_sas(cursor, simulaciones, log=log)
    log(f'Archivos para SAS generados en carpeta {reav_config.dir_export_sas}')

def _do_exporta_a_sas(cursor, simulaciones, log=win_main.tkprintln):
    exportador = crea_exportador_sas(simulaciones, log=log)
    exporta_sas_simulaciones(   cursor, simulaciones, exportador, log) # archivo de simulaciones
    exporta_sas_predios(        cursor, simulaciones, exportador, log) # archivo de predios
    exporta_sas_lineas(         cursor, simulaciones, exportador, log) # archivo de lineas
    exporta_sas_predios_vig_sim(cursor, simulaciones, exportador, log) # archivo de predios vigente/simulacion
    exporta_sas_lineas_vig_sim( cursor, simulaciones, exportador, log) # archivo de lineas vigente/simulacion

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

def crea_exportador_sas(simulaciones, log=win_main.tkprintln):
    return Exportador(reav_config.dir_export_sas, simulaciones, log=log)

def exporta_sas_simulaciones(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sas(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_SIMULACIONES, 'simulaciones.csv')

def exporta_sas_predios(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sas(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_PREDIOS, 'predios.csv')

def exporta_sas_lineas(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sas(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_LINEAS, 'lineas.csv')

def exporta_sas_predios_vig_sim(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sas(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_PREDIOS_VIGENTES_SIMULACION, 'predios_vig_sim.csv')

def exporta_sas_lineas_vig_sim(cursor, simulaciones, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sas(simulaciones, log=log)
    exportador.exporta_archivo(cursor, dao_export_sas.SQL_EXPORT_SAS_LINEAS_VIGENTES_SIMULACION, 'lineas_vig_sim.csv')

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

if __name__ == '__main__':
    from bd.bd_connection import get_connection
    reav_config.set_data()
    with get_connection() as connection:
        with connection.cursor() as cursor:
            # _procesa_sql(cursor, dao_export_sas.SQL_EXPORT_SAS_PREDIOS, [1], 'predios.csv', log=print)
            # _do_exporta_a_sas(cursor, [1, 2], log=print)
            exporta_sas_lineas(cursor, [3, 4], log=print)
