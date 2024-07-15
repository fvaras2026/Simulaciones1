import os
import shutil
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
                 sql_insert_stage=None,
                 sql_insert_param=None,
                 moneda_montos=None) -> None:
        self._nombre_param = nombre_param
        self._titulo_archivo = titulo_archivo
        self._tabla_stage = tabla_stage
        self._sql_insert_stage = sql_insert_stage
        self._sql_insert_param = sql_insert_param
        self._moneda_montos = moneda_montos

    def procesa(self):
        filepath = self.selecciona_archivo()
        if not filepath: return

        connection = bd_connection.get_connection()
        with connection.cursor() as cursor:
            self.truncate_stage(cursor)
            std_filepath = filepath.replace('\\', '/')
            std_filepath = std_filepath.replace(reav_config.dir_servidor, 
                                                reav_config.dir_servidor_vista_servidor)
            self.insert_stage(cursor, std_filepath)
            connection.commit()
            os.remove(filepath)

            id_param_vigente = self.get_id_param_vigente(cursor)
            self.desactiva_param_vigente(cursor, id_param_vigente)

            id_param = self.insert_cabecera_param(cursor)
            self.insert_param(cursor, id_param)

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

    def insert_stage(self, cursor, filepath):
        if self._sql_insert_stage:
            cursor.execute(self._sql_insert_stage.format(filepath))

    def get_id_param_vigente(self, cursor):
        sql = '''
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
        sql = '''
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
        sql = '''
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

    def insert_param(self, cursor, id_param):
        if self._sql_insert_param:
            cursor.execute(self._sql_insert_param, (id_param,))
