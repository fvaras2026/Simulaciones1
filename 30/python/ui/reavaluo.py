from mysql.connector.errors import Error as MysqlError

import tkinter as tk
import traceback

import carga_catastro
import carga_param_predio
import carga_param_construccion
import carga_param_terreno
import carga_param_giro
import config
import reav_config
import win_main
import win_procesa_simulacion
import win_simulaciones

def close_app():
    win_main.destroy()

def report_callback_exception(*args):
    err = traceback.format_exception(*args)

    if args:
        error = args[1]
        if isinstance(error, MysqlError):
            tk.messagebox.showerror('Error', f'Error de base de datos: {error}')
            print(err)
            return

    tk.messagebox.showerror('Exception', err)

if __name__ == '__main__':
    win = tk.Tk()
    win.protocol('WM_DELETE_WINDOW', close_app)    
    win.title('Simulación reavalúo')
    win.report_callback_exception = report_callback_exception
    win.geometry(reav_config.geometry)

    win.grid_columnconfigure(0, weight = 1)
    win.grid_rowconfigure(0, weight = 10)
    win.grid_rowconfigure(1, weight = 1)

    win_main.init(win)

    reav_config.set_data(win)

    menubar = tk.Menu()

    # menu configuracion
    config_menu = tk.Menu(menubar, tearoff=False)
    config_menu.add_command(
        label='Seleccionar reavalúo...',
        command=config.seleccionar_reavaluo
    )

    # menu catastro
    catastro_menu = tk.Menu(menubar, tearoff=False)
    catastro_menu.add_command(
        label='Registrar catastro...',
        command=carga_catastro.carga_catastro
    )

    # menu parametros
    param_menu = tk.Menu(menubar, tearoff=False)

    # menu parametros terreno
    param_datos_terreno_menu = tk.Menu(menubar, tearoff=False)
    param_datos_terreno_menu.add_command(
        label='De predios...',
        command=carga_param_terreno.carga_datos_terreno_predios
    )
    param_datos_terreno_menu.add_command(
        label='De líneas...',
        command=carga_param_terreno.carga_datos_terreno_lineas
    )

    # menu parametros terreno
    param_terreno_menu = tk.Menu(menubar, tearoff=False)
    param_terreno_menu.add_cascade(menu=param_datos_terreno_menu, label='Datos de terreno')
    param_terreno_menu.add_command(
        label='Coeficiente de altura...',
        command=carga_param_terreno.carga_factor_altura
    )
    param_terreno_menu.add_command(
        label='Coeficiente de superficie...',
        command=carga_param_terreno.carga_factor_superficie
    )
    param_terreno_menu.add_command(
        label='Valores de terreno...',
        command=carga_param_terreno.carga_valores_terreno
    )

    # menu parametros construccion
    param_construccion_menu = tk.Menu(menubar, tearoff=False)
    # param_construccion_menu.add_command(
    #     label='Coeficiente comercial'
    # )
    # param_construccion_menu.add_command(
    #     label='Coeficiente de depreciación'
    # )
    param_construccion_menu.add_command(
        label='Coeficiente de construcción en altura...',
        command=carga_param_construccion.carga_factor_pisos
    )
    param_construccion_menu.add_command(
        label='Valores de construcción...',
        command=carga_param_construccion.carga_valores_construccion
    )

    # menu parametros predios
    param_predios_menu = tk.Menu(menubar, tearoff=False)
    param_predios_menu.add_command(
        label='Predios SNE...',
        command=carga_param_predio.carga_predios_sne
    )
    param_predios_menu.add_command(
        label='Predios descartados...',
        command=carga_param_predio.carga_predios_descartados
    )
    param_predios_menu.add_command(
        label='Ubicación...',
        command=carga_param_predio.carga_ubicacion
    )

    # menu parametros giro
    param_giro_menu = tk.Menu(menubar, tearoff=False)
    param_giro_menu.add_command(
        label='Predios sin sobretasa...',
        command=carga_param_giro.carga_predios_sin_sobretasa
    )

    # menu simulaciones
    simulacion_menu = tk.Menu(menubar, tearoff=False)
    simulacion_menu.add_command(
        label='Simulaciones realizadas...',
        command=win_simulaciones.win_simulaciones
    )
    simulacion_menu.add_command(
        label="Simular...",
        command=win_procesa_simulacion.win_procesa_simulacion
    )
    simulacion_menu.add_command(
        label="Exportar a SAS...",
        command=win_procesa_simulacion.exporta_a_sas
        # command=exporta_a_sas.exporta_a_sas
    )

    param_menu.add_cascade(menu=param_terreno_menu, label='De terreno')
    param_menu.add_cascade(menu=param_construccion_menu, label='De construcción')
    param_menu.add_cascade(menu=param_predios_menu, label='De predios')
    param_menu.add_cascade(menu=param_giro_menu, label='De giro')

    menubar.add_cascade(menu=config_menu, label='Configuración')
    menubar.add_cascade(menu=catastro_menu, label='Catastro')
    menubar.add_cascade(menu=param_menu, label='Parámetros')
    menubar.add_cascade(menu=simulacion_menu, label='Simulación')

    win.config(menu=menubar)
    win.mainloop()
