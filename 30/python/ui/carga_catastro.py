from tkinter import filedialog

import carga_catastro_bienes_comunes
import carga_catastro_giro
import carga_catastro_lineas
import carga_catastro_predios

def carga_catastro():
    filepath = filedialog.askdirectory(title='Seleccione carpeta catastro')
    carga_catastro_predios.carga_catastro_predios(filepath)
    carga_catastro_bienes_comunes.carga_catastro_bienes_comunes(filepath)
    carga_catastro_lineas.carga_catastro_lineas(filepath)    
    carga_catastro_giro.carga_catastro_giro(filepath)    
