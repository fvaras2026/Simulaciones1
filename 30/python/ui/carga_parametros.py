import os
import shutil
import string
import tempfile
import tkinter as tk
from tkinter import filedialog

import bd_connection
import reav_config

class CargaParametros:
    def __init__(self, 
                 nombre_param,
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
        if not filepath: return

        connection = bd_connection.get_connection()
        with connection.cursor() as cursor:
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
            return (id_param_vigente, id_param)

    def selecciona_archivo(self):
        title = 'Seleccione archivo'
        if self._titulo_archivo:
            title += ' - ' + self._titulo_archivo
        file_path = filedialog.askopenfilename(
                      title=title,
                      filetypes=[('Todos los archivos', '*.*')])
        if not file_path:
            return
        
        fp = tempfile.NamedTemporaryFile(dir=reav_config.dir_servidor, suffix='.txt')
        fp.close()
        shutil.copy(file_path, fp.name, follow_symlinks=True)
        return fp.name

    def truncate_stage(self, cursor):
        if self._tabla_stage:
            cursor.execute('truncate table ' + self._tabla_stage)

    def get_id_param_vigente(self, cursor):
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
        return cursor.lastrowid

    def desactiva_param_vigente(self, cursor, id_param_vigente):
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

    def insert_archivo(self, cursor, filepath, id_param):
        if self._sql_insert_archivo:
            sql = self._sql_insert_archivo
            args = {'archivo': filepath}
            if '{id_param}' in sql:
                args['id_param'] = id_param
            sql = string.Formatter().vformat(sql, None, args)
            if '%s' in sql:
                cursor.execute(sql, (id_param,))
            else:
                cursor.execute(sql)

    def post_insert_archivo(self, cursor, id_param):
        if self._sql_post_insert_archivo:
            sql = self._sql_post_insert_archivo
            args = {}
            if '{id_param}' in sql:
                args['id_param'] = id_param
            if args:
                sql = string.Formatter().vformat(sql, None, args)
            if '%s' in sql:
                cursor.execute(sql, (id_param,))
            else:
                cursor.execute(sql)
