import shutil
import tempfile
import tkinter as tk
from tkinter import filedialog

import bd_connection
import config

def carga_valores_terreno():
    file_path = filedialog.askopenfilename(title="Seleccione archivo con valores de terreno", 
                                           filetypes=[("Archivos de texto", "*.txt"), ("Todos los archivos", "*.*")])
    if file_path:
        with tempfile.NamedTemporaryFile(dir=config.dir_servidor, suffix='.txt') as fp:
            fp.close()
            shutil.copy(file_path, fp.name, follow_symlinks=True)

            connection = bd_connection.get_connection()

            connection.cursor().execute('truncate table av30_stage.area_homogenea')
            connection.commit()