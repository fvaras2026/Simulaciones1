import os
import shutil
import tempfile
import tkinter as tk
from tkinter import filedialog

import bd_connection
import config

def carga_valores(valores, tabla_stage, f_carga_stage=None, f_carga_modelo=None):
    file_path = filedialog.askopenfilename(title="Seleccione archivo - " + valores, 
                                           filetypes=[("Todos los archivos", "*.*")])
    if file_path:
        with tempfile.NamedTemporaryFile(dir=config.dir_servidor, suffix='.txt') as fp:
            fp.close()
            shutil.copy(file_path, fp.name, follow_symlinks=True)

            connection = bd_connection.get_connection()

            connection.cursor().execute('truncate table av30_stage.area_homogenea')
            connection.commit()

            # procesa carga en stage
            filepath = fp.name.replace('\\', '/')
            filepath = filepath.replace(config.dir_servidor, config.dir_servidor_vista_servidor)
            if f_carga_stage:
                f_carga_stage(filepath)

            # eliminar archivo
            os.remove(fp.name)

            # procesa carga en modelo
            if f_carga_modelo:
                f_carga_modelo()
