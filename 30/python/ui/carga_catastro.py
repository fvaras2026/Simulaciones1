import datetime
from tkinter import filedialog

import busy_cursor
import carga_catastro_bienes_comunes
import carga_catastro_giro
import carga_catastro_lineas
import carga_catastro_predios

from bd.bd_connection import get_connection

def carga_catastro():
    filepath = filedialog.askdirectory(title='Seleccione carpeta catastro')
    carga_catastro_predios.carga_catastro_predios(filepath)
    carga_catastro_bienes_comunes.carga_catastro_bienes_comunes(filepath)
    carga_catastro_lineas.carga_catastro_lineas(filepath)    
    carga_catastro_giro.carga_catastro_giro(filepath)    

    # TODO: obtener estos datos de un form!
    connection = get_connection()
    with (connection.cursor() as cursor, busy_cursor.BusyCursor()):
        cursor.callproc('avaluo30.cat_insert',          # procedimiento
                        ('18',                          # EAC
                         '2024-07-24 00:00:00',         # fecha catastro
                         20241,                         # moneda giro
                         20241,                         # moneda simulacion
                         'catastro SNE 24-jul-2024',    # nombre catastro
                        )
        ) 
