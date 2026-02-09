from . import busy_cursor
from . import reav_config
from . import win_main
from .dao import dao_export_sdti
from .dao import dao_simulacion
from .exportador import Exportador

def exporta_sdti(cursor, simulacion, log=win_main.tkprintln):
    with busy_cursor.BusyCursor():
        _do_exporta_sdti(cursor, simulacion, log=log)

def _do_exporta_sdti(cursor, simulacion, log=win_main.tkprintln):
    log(f'Exportando archivos de simulación {simulacion} en carpeta {reav_config.dir_export_sdti}...')

    # archivos con avaluo y contribuciones
    exportador = crea_exportador_sdti(simulacion, log=log)
    exporta_sdti_bienes_comunes(     cursor, simulacion, exportador, log) # archivo de bienes comunes
    exporta_sdti_cartas_1(           cursor, simulacion, exportador, log) # archivo de cartas (1)
    exporta_sdti_cartas_2(           cursor, simulacion, exportador, log) # archivo de cartas (2)
    exporta_sdti_giro(               cursor, simulacion, exportador, log) # archivo de contribuciones
    exporta_sdti_lineas_construccion(cursor, simulacion, exportador, log) # archivo de lineas de construccion
    exporta_sdti_lineas_suelo(       cursor, simulacion, exportador, log) # archivo de lineas de suelo
    exporta_sdti_lineas_terreno(     cursor, simulacion, exportador, log) # archivo de lineas de terreno
    exporta_sdti_padres_hijos(       cursor, simulacion, exportador, log) # archivo de padres e hijos
    # exporta_sdti_rol_cobro(          cursor, simulacion, exportador, log) # archivo de rol de cobro
    # exporta_sdti_simlinpre(          cursor, simulacion, exportador, log) # archivo de lineas
    # exporta_sdti_simpreeac(          cursor, simulacion, exportador, log) # archivo de predios

    log(f'Archivos de simulación generados en carpeta {reav_config.dir_export_sdti}')

def crea_exportador_sdti(simulacion, log=win_main.tkprintln):
    return Exportador(reav_config.dir_export_sdti, simulacion, crea_carpeta_simulacion=True, log=log)

def exporta_sdti_bienes_comunes(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_BIENES_COMUNES, 'BRTMPCARBC.txt')

def exporta_sdti_cartas_1(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_CARTAS_1, 'BRTMPCARE1.txt')

def exporta_sdti_cartas_2(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_CARTAS_2, 'BRTMPCARE2.txt')

def exporta_sdti_giro(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_GIRO, 'BRTMPCARCO.txt')

def exporta_sdti_lineas_construccion(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_LINEAS_CONSTRUCCION, 'BRTMPCARLC.txt')

def exporta_sdti_lineas_suelo(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if dao_simulacion.contempla_proceso_suelo(cursor, reav_config.eac, simulacion):
        if not exportador:
            exportador = crea_exportador_sdti(simulacion, log=log)
        exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_LINEAS_SUELO, 'BRTMPCARLS.txt')

def exporta_sdti_lineas_terreno(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if dao_simulacion.contempla_proceso_terreno(cursor, reav_config.eac, simulacion):
        if not exportador:
            exportador = crea_exportador_sdti(simulacion, log=log)
        exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_LINEAS_TERRENO, 'BRTMPCARLT.txt')

def exporta_sdti_padres_hijos(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_PADRES_HIJOS, 'BRTMPCARPH.txt')

def exporta_sdti_rol_cobro(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_ROL_COBRO, 'REA_ROLCOBRO.txt')

def exporta_sdti_simlinpre(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_SIMLINPRE, 'simlinpre.txt')

def exporta_sdti_simpreeac(cursor, simulacion, exportador=None, log=win_main.tkprintln):
    if not exportador:
        exportador = crea_exportador_sdti(simulacion, log=log)
    exportador.exporta_archivo(cursor, dao_export_sdti.SQL_EXPORT_SIMPREEAC, 'simpreeac.txt')

if __name__ == '__main__':
    import argparse
    import sys
    from bd.bd_connection import get_connection

    parser = argparse.ArgumentParser()
    parser.add_argument(
        '-a', '--agno',
        type=int,
        default=2026,
        choices=(2025, 2026),
        help='año operación (default: 2026)'
    )
    parser.add_argument(
        '-s', '--simulacion',
        type=int,
        help='simulación'
    )
    parser.add_argument(
        'archivos',
        nargs='*'
    )
    
    args = parser.parse_args()

    reavaluos = {
        2025: '2025 SNE',
        2026: '2026 no agrícola'
    }

    '''
    try:
        simulacion = int(sys.argv[1])
    except:
        print(f'uso: python {sys.argv[0]} <simulación> [archivo1, archivo2, ...]')

    archivos = sys.argv[2:]
    '''

    agno = args.agno
    simulacion = args.simulacion
    archivos = args.archivos

    reav_config.set_reavaluo(reavaluos[agno])
    print('EAC:', reav_config.eac)
    print('simulación:', simulacion)
    print('archivos:', archivos)

    with get_connection() as connection:
        with connection.cursor() as cursor:
            if (archivos):
                exportador = crea_exportador_sdti(simulacion, log=print)
                for archivo in archivos:
                    match archivo:
                        case 'bc':
                            exporta_sdti_bienes_comunes(     cursor, simulacion, exportador, log=print)
                        case 'c1':
                            exporta_sdti_cartas_1(           cursor, simulacion, exportador, log=print)
                        case 'c2':
                            exporta_sdti_cartas_2(           cursor, simulacion, exportador, log=print)
                        case 'giro':
                            exporta_sdti_giro(               cursor, simulacion, exportador, log=print)
                        case 'lc':
                            exporta_sdti_lineas_construccion(cursor, simulacion, exportador, log=print)
                        case 'ls':
                            exporta_sdti_lineas_suelo(       cursor, simulacion, exportador, log=print)
                        case 'lt':
                            exporta_sdti_lineas_terreno(     cursor, simulacion, exportador, log=print)
                        case 'ph':
                            exporta_sdti_padres_hijos(       cursor, simulacion, exportador, log=print)
                        case 'rc':
                            exporta_sdti_rol_cobro(          cursor, simulacion, exportador, log=print)
                        case 'slp':
                            exporta_sdti_simlinpre(          cursor, simulacion, exportador, log=print)
                        case 'spe':
                            exporta_sdti_simpreeac(          cursor, simulacion, exportador, log=print)
                        case _:
                            print(f'archivo {archivo} inválido')
            else:
                _do_exporta_sdti(cursor, simulacion, log=print)
