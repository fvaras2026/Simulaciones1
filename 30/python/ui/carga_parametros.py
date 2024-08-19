import os
import string
import tempfile
from tkinter import filedialog

import bd_connection
import busy_cursor
import fileutils
import reav_config
import win_main

# variable para controlar ejecucion SQL (se omite SQL en pruebas)
_do_sql = False

class CargaParametros:
    def __init__(self, 
                 nombre_param=None,
                 titulo_archivo=None,
                 tabla_stage=None, 
                 sql_insert_archivo=None,
                 sql_post_insert_archivo=None,
                 moneda_montos=None) -> None:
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
        win_main.tkprintln('Archivo copiado a servidor')
        return fp.name

    def procesa_archivo_servidor(self, filepath):
        connection = bd_connection.get_connection()
        with connection.cursor() as cursor:
            id_param = None
            if self._nombre_param:
                id_param_vigente = self.get_id_param_vigente(cursor)
                self.desactiva_param_vigente(cursor, id_param_vigente)
                id_param = self.insert_cabecera_param(cursor)

            self.truncate_stage(cursor)

            std_filepath = filepath.replace('\\', '/')
            std_filepath = std_filepath.replace(reav_config.dir_servidor, 
                                                reav_config.dir_servidor_vista_servidor)
            self.insert_archivo(cursor, std_filepath, id_param)
            os.remove(filepath)

            # post insert archivo:
            # - copia datos desde stage a modelo
            # - reemplaza rol actual por rol CNP
            # - ...
            self.post_insert_archivo(cursor, id_param)

            connection.commit()

            if self._nombre_param:
                return (id_param_vigente, id_param)

    def truncate_stage(self, cursor):
        if self._tabla_stage:
            if _do_sql:
                cursor.execute('truncate table ' + self._tabla_stage)
            win_main.tkprintln(f'Tabla stage reiniciada: {self._tabla_stage}')

    def get_id_param_vigente(self, cursor):
        if _do_sql:
            sql = r'''
                select max(id)
                    from av30_proceso.param_compuesto
                where nombre = %s
                    and eac = %s
                    and activo = 1
                '''
            cursor.execute(sql, (self._nombre_param, reav_config.eac))
            return cursor.fetchone()[0]

    def insert_cabecera_param(self, cursor):
        # inserta cabecera de datos (av30_proceso.param_compuesto)
        id_param = None
        if _do_sql:
            sql = r'''
                insert into av30_proceso.param_compuesto(
                        nombre, 
                        fecha_creacion,
                        eac,
                        activo,
                        tipo_moneda_montos,
                        moneda_montos,
                        descripcion) 
                values (
                        %s, 
                        sysdate(),
                        %s,
                        1,
                        %s,
                        %s,
                        %s
                        )
                '''
            cursor.execute(sql, (self._nombre_param, 
                                reav_config.eac, 
                                '$' if self._moneda_montos else None, 
                                self._moneda_montos, 
                                self._nombre_param))
            id_param = cursor.lastrowid

        win_main.tkprintln(f'Cabecera parámetro nuevo creada: {id_param}')
        return id_param

    def desactiva_param_vigente(self, cursor, id_param_vigente):
        if _do_sql:
            sql = r'''
                update av30_proceso.param_compuesto
                    set activo = 0
                    where nombre = %s
                    and eac = %s
                    and id = %s
                    and activo = 1
                '''
            cursor.execute(sql, (self._nombre_param, 
                                reav_config.eac, 
                                id_param_vigente))
        win_main.tkprintln(f'Parámetro vigente desactivado: {id_param_vigente}')

    def insert_archivo(self, cursor, filepath, id_param):
        if self._sql_insert_archivo:
            if _do_sql:
                sql = self._sql_insert_archivo
                kwargs = {'archivo': filepath}
                if '{id_param}' in sql:
                    kwargs['id_param'] = id_param
                sql = string.Formatter().vformat(format_string=sql, args=None, kwargs=kwargs)
                if '%s' in sql:
                    cursor.execute(sql, (id_param,))
                else:
                    cursor.execute(sql)
            # win_main.tkprintln(f'Archivo registrado: {filepath}')
            win_main.tkprintln('Archivo registrado en base de datos')

    def post_insert_archivo(self, cursor, id_param):
        if self._sql_post_insert_archivo:
            if _do_sql:
                sql = self._sql_post_insert_archivo
                kwargs = {}
                if '{id_param}' in sql:
                    kwargs['id_param'] = id_param
                if kwargs:
                    sql = string.Formatter().vformat(format_string=sql, args=None, kwargs=kwargs)
                if '%s' in sql:
                    cursor.execute(sql, (id_param,))
                else:
                    cursor.execute(sql)
            win_main.tkprintln(f'Datos parámetro procesados: {id_param}')

def carga_archivo(carpeta, archivo, tabla_stage, sql):
    carga_param = CargaParametros(tabla_stage=tabla_stage, sql_insert_archivo=sql)
    carga_param.procesa_archivo(os.sep.join([carpeta, archivo]))
