import os
import shutil
import tempfile
import tkinter as tk
from tkinter import filedialog

import bd_connection
import reav_config

def carga_valores(valores, 
                  tabla_stage, 
                  nombre_param,
                  moneda_montos=None,
                  f_carga_stage=None, 
                  f_carga_modelo=None):
    file_path = filedialog.askopenfilename(title="Seleccione archivo - " + valores, 
                                           filetypes=[("Todos los archivos", "*.*")])
    if file_path:
        with tempfile.NamedTemporaryFile(dir=config.dir_servidor, suffix='.txt') as fp:
            fp.close()
            shutil.copy(file_path, fp.name, follow_symlinks=True)

            connection = bd_connection.get_connection()

            with connection.cursor() as cursor:
                if tabla_stage:
                    cursor.execute('truncate table ' + tabla_stage)

                # procesa carga en stage
                filepath = fp.name.replace('\\', '/')
                filepath = filepath.replace(reav_config.dir_servidor, reav_config.dir_servidor_vista_servidor)
                if f_carga_stage:
                    f_carga_stage(filepath)
                    connection.commit()

                # elimina archivo
                os.remove(fp.name)

                # inserta cabecera de datos (av30_proceso.param_compuesto)
                sql = '''
                      insert into av30_proceso.param_compuesto(
                          nombre, 
                          fecha_creacion,
                          eac,
                          activo,
                          moneda_montos,
                          descripcion) 
                      values (
                          %s, 
                          sysdate(),
                          %s,
                          1,
                          %s,
                          %s
                          )
                      '''
                cursor.execute(sql, (nombre_param, reav_config.eac, moneda_montos, nombre_param))
                id_param = cursor.lastrowid
                print(id_param)

                # desactiva parametros anteriores
                sql = '''
                      update av30_proceso.param_compuesto
                         set activo = 0
                       where nombre = %s
                         and eac = %s
                         and activo = 1
                         and id <> %s
                      '''
                cursor.execute(sql, (nombre_param, reav_config.eac, id_param))

                # procesa carga en modelo
                if f_carga_modelo:
                    f_carga_modelo()

                connection.commit()