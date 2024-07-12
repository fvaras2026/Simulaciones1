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
    if not file_path:
        return
    
    fp = tempfile.NamedTemporaryFile(dir=reav_config.dir_servidor, suffix='.txt')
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

        # obtiene id param vigente
        sql = '''
                select max(id)
                  from av30_proceso.param_compuesto
                 where nombre = %s
                   and eac = %s
                   and activo = 1
                '''
        cursor.execute(sql, (nombre_param, reav_config.eac))
        id_param_vigente = cursor.fetchone()[0]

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
        cursor.execute(sql, (nombre_param, reav_config.eac, '$' if moneda_montos else None, moneda_montos, nombre_param))
        id_param = cursor.lastrowid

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
            f_carga_modelo(id_param)

        connection.commit()
        return (id_param_vigente, id_param)