from tkinter import filedialog

import carga_catastro_predios

def carga_catastro():
    filepath = filedialog.askdirectory(title='Seleccione carpeta catastro')
    carga_catastro_predios.carga_catastro_predios(filepath)
    
