import os
import pathlib
import string

from . import reav_config

class Exportador:

    def __init__(self, carpeta, simulacion, log=print, crea_carpeta_simulacion=False):
        self.carpeta = carpeta
        self.simulacion = simulacion
        self.log = log
        self.crea_carpeta_simulacion = crea_carpeta_simulacion

    def exporta_archivo(self, cursor, sql, archivo):
        self.log(f'Exportando archivo {archivo}...')

        if self.crea_carpeta_simulacion:
            carpeta = '{}/{:02d}'.format(self.carpeta, self.simulacion)
            try:
                os.mkdir(carpeta)
            except OSError:
                pass
        else:
            carpeta = self.carpeta

        pathlib.Path('/'.join([carpeta, archivo])).unlink(missing_ok=True)

        kwargs = {}
        if '{directorio}' in sql:
            # param directorio, reemplaza param configurado por vista desde servidor MySQL
            kwargs['directorio'] = carpeta.replace(reav_config.dir_servidor, 
                                                   reav_config.dir_servidor_vista_servidor)
        if '{archivo}' in sql:
            # param archivo
            kwargs['archivo'] = archivo
        if '{eac}' in sql:
            # param EAC: '18'
            kwargs['eac'] = f"'{reav_config.eac}'"        
        if '{simulacion}' in sql:
            kwargs['simulacion'] = self.simulacion
        if '{simulaciones}' in sql:
            try:
                # param simulaciones: (60,61)
                s = '('
                sep = ''
                for sim in self.simulacion:
                    s += f'{sep}{sim}'
                    sep = ','
                s += ')'
                kwargs['simulaciones'] = s
            except TypeError:
                kwargs['simulaciones'] = f'({self.simulacion})'

        sql = string.Formatter().vformat(format_string=sql, args=None, kwargs=kwargs)

        # print(sql)
        cursor.execute(sql)
