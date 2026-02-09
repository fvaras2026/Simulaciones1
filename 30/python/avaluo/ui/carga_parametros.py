from collections.abc import Mapping
import os
import string
import tempfile
from tkinter import filedialog

from bd import bd_connection
from . import busy_cursor
from . import fileutils
from . import reav_config
from . import win_main
from .dao import dao_param

# variable para controlar ejecucion SQL (se omite SQL en pruebas)
_do_sql = True

class CargaParametros:
    def __init__(self, 
                 connection,
                 nombre_param=None,
                 titulo_archivo=None,
                 tabla_stage=None, 
                 sql_insert_archivo=None,
                 sql_post_insert_archivo=None,
                 moneda_montos=None) -> None:
        self._connection = connection
        self._nombre_param = nombre_param
        self._titulo_archivo = titulo_archivo
        self._tabla_stage = tabla_stage
        self._sql_insert_archivo = sql_insert_archivo
        self._sql_post_insert_archivo = sql_post_insert_archivo
        self._moneda_montos = moneda_montos

    def procesa(self):
        filepath = self.selecciona_archivo()
        if filepath:
            win_main.tkprintln(f'Procesando archivo {filepath} ...')
            result = self.procesa_archivo(filepath)
            win_main.tkprintln(f'Archivo {filepath} procesado')
            return result

    def selecciona_archivo(self):
        title = 'Seleccione archivo'
        if self._titulo_archivo:
            title += ' - ' + self._titulo_archivo
        return filedialog.askopenfilename(
                            title=title,
                            filetypes=[('Todos los archivos', '*.*')])

    def procesa_archivo(self, filepath):
        # retorna tupla (archivo copiado, id anterior, id nuevo)
        with busy_cursor.BusyCursor():
            return (filepath, ) + self.procesa_archivo_servidor(self.crea_copia_servidor(filepath))

    def crea_copia_servidor(self, filepath):
        fp = tempfile.NamedTemporaryFile(dir=reav_config.dir_servidor, suffix='.txt')
        fp.close()
        fileutils.filecopy(filepath, fp.name, replace=lambda l : l.replace('\\', '/'))
        # win_main.tkprintln(f'Archivo copiado a servidor: {fp.name}')
        win_main.tkprintln(f'Archivo copiado a servidor: {fp.name}')
        return fp.name

    def procesa_archivo_servidor(self, filepath):
        with self._connection.cursor() as cursor:
            id_param = None
            if self._nombre_param:
                id_param_vigente = self.get_id_param_vigente(cursor)
                id_param = self.insert_cabecera_param(cursor)

            self.truncate_stage(cursor)

            std_filepath = filepath.replace('\\', '/')
            std_filepath = std_filepath.replace(reav_config.dir_servidor, 
                                                reav_config.dir_servidor_vista_servidor)
            print('Insertando archivo:', std_filepath)
            self.insert_archivo(cursor, std_filepath, id_param)
            os.remove(filepath)

            # post insert archivo:
            # - copia datos desde stage a modelo
            # - reemplaza rol actual por rol CNP
            # - ...
            self.post_insert_archivo(cursor, id_param)

            if self._nombre_param:
                self.desactiva_param_vigente(cursor, id_param_vigente)
                return (id_param_vigente, id_param)

    def truncate_stage(self, cursor):
        if self._tabla_stage:
            if _do_sql:
                cursor.execute('truncate table ' + self._tabla_stage)
            win_main.tkprintln(f'Tabla stage reiniciada: {self._tabla_stage}')

    def get_id_param_vigente(self, cursor):
        if _do_sql:
            return dao_param.get_id_param_vigente(cursor, reav_config.eac, self._nombre_param)

    def insert_cabecera_param(self, cursor):
        # inserta cabecera de datos (av30_proceso.param_compuesto)
        id_param = None
        if _do_sql:
            id_param = dao_param.insert_cabecera_param(cursor, 
                                                       reav_config.eac, 
                                                       self._nombre_param, 
                                                       self._moneda_montos)

        win_main.tkprintln(f'Cabecera parámetro nuevo creada: {id_param}')
        return id_param

    def desactiva_param_vigente(self, cursor, id_param_vigente):
        if _do_sql:
            dao_param.desactiva_param_vigente(cursor, 
                                              reav_config.eac, 
                                              self._nombre_param, 
                                              id_param_vigente)
        win_main.tkprintln(f'Parámetro vigente desactivado: {id_param_vigente}')

    def insert_archivo(self, cursor, filepath, id_param):
        if self._sql_insert_archivo:
            self._procesa_sql(cursor, self._sql_insert_archivo, archivo=filepath, id_param=id_param)
            win_main.tkprintln('Archivo registrado en base de datos')

    def post_insert_archivo(self, cursor, id_param):
        if self._sql_post_insert_archivo:
            self._procesa_sql(cursor, self._sql_post_insert_archivo, id_param=id_param)
            win_main.tkprintln(f'Datos parámetro procesados: {id_param}')

    def _procesa_sql(self, cursor, sql, archivo=None, id_param=None):
        if _do_sql:
            kwargs = {}
            if '{archivo}' in sql:
                kwargs['archivo'] = archivo
            if '{eac}' in sql:
                kwargs['eac'] = f"'{reav_config.eac}'"
            if '{id_param}' in sql:
                kwargs['id_param'] = id_param
            if kwargs:
                sql = string.Formatter().vformat(format_string=sql, args=None, kwargs=kwargs)
            if '%s' in sql:
                cursor.execute(sql, (id_param,))
            else:
                cursor.execute(sql)

class ResultadoCargaParametros:
    def __init__(self, connection, tabla_param, llave, valores, id_param_1, id_param_2=None):
        self.connection = connection
        self.tabla_param = tabla_param
        self.llave = llave
        self.valores = valores
        if id_param_2:
            self.id_param_viejo = id_param_1
            self.id_param_nuevo = id_param_2
        else:
            self.id_param_viejo = None
            self.id_param_nuevo = id_param_1

        self.num_registros_eliminados = None
        self.num_registros_agregados = None
        self.num_registros_iguales = None
        self.num_registros_modificados = None
        
        self.registros_eliminados = None
        self.registros_agregados = None
        self.registros_modificados = None

        self.dao_compara_param = dao_param.DaoComparaParam(tabla_param, llave, valores)

        self.crea_resumen()

    def crea_resumen(self):
        with self.connection.cursor() as cursor:
            if self.id_param_viejo:
                self.param_viejo = self.get_info(cursor, self.id_param_viejo)
            self.param_nuevo = self.get_info(cursor, self.id_param_nuevo)

            self.num_registros_eliminados = 0
            self.num_registros_agregados = self.param_nuevo['num_registros']
            self.num_registros1 = 0
            self.num_registros2 = self.num_registros_agregados
            self.num_registros_interseccion = 0
            self.num_registros_iguales = 0
            self.num_registros_modificados = 0
            if self.id_param_viejo:
                self.num_registros_eliminados = self.get_diferencia_count(cursor, self.id_param_viejo, self.id_param_nuevo)
                self.num_registros_agregados  = self.get_diferencia_count(cursor, self.id_param_nuevo, self.id_param_viejo)
                self.num_registros1 = self.get_count(cursor, self.id_param_viejo)
                self.num_registros_iguales, self.num_registros2 = self.get_iguales_todos_count(cursor)
                self.num_registros_interseccion = self.num_registros1 - self.num_registros_eliminados
                self.num_registros_modificados = self.num_registros_interseccion - self.num_registros_iguales
                self.registros_modificados = self.get_registros_modificados(cursor)
                self.registros_eliminados = self.get_registros_diferencia(cursor, self.id_param_viejo, self.id_param_nuevo)
                self.registros_agregados = self.get_registros_diferencia(cursor, self.id_param_nuevo, self.id_param_viejo)

        if self.num_registros_eliminados is None:
            self.num_registros_eliminados = 0
        if self.num_registros_agregados is None:
            self.num_registros_agregados = 0
        if self.num_registros_iguales is None:
            self.num_registros_iguales = 0
        if self.num_registros_modificados is None:
            self.num_registros_modificados = 0

        win_main.tkprintln('Resumen carga de parámetro creado')

    def get_info(self, cursor, id_param):
        return dao_param.get_info_param(cursor, self.tabla_param, id_param)

    def get_count(self, cursor, id_param):
        return self.dao_compara_param.get_count(cursor, id_param)

    def get_diferencia_count(self, cursor, id_param_1, id_param_2):
        return self.dao_compara_param.get_diferencia_count(cursor, id_param_1, id_param_2)

    def get_iguales_todos_count(self, cursor):
        return self.dao_compara_param.get_iguales_todos_count(cursor, self.id_param_viejo, self.id_param_nuevo)

    def get_registros_modificados(self, cursor):
        return self.dao_compara_param.get_registros_modificados(cursor, self.id_param_viejo, self.id_param_nuevo)

    def get_registros_diferencia(self, cursor, id_param_1, id_param_2):
        return self.dao_compara_param.get_registros_diferencia(cursor, id_param_1, id_param_2)

    def print_resumen(self):
        print('ResultadoCargaParametros:')
        print(f'   1 {self.num_registros1}')
        print(f'   2 {self.num_registros2}')
        print(f'   - {self.num_registros_eliminados}')
        print(f'   + {self.num_registros_agregados}')
        print(f'   = {self.num_registros_iguales}')
        print(f'  <> {self.num_registros_modificados}')


def carga_archivo(carpeta, archivo, tabla_stage, sql):
    with bd_connection.get_connection() as connection:
        carga_param = CargaParametros(connection, tabla_stage=tabla_stage, sql_insert_archivo=sql)
        carga_param.procesa_archivo(os.sep.join([carpeta, archivo]))
        connection.commit()
