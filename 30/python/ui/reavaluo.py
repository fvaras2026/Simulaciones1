import tkinter as tk

import carga_catastro
import carga_datos_terreno_lineas
import carga_datos_terreno_predios
import carga_factor_altura
import carga_factor_superficie
import carga_predios_sne
import carga_ubicacion
import carga_valores_construccion
import carga_valores_terreno
import data
import reav_config
import win_exporta_sas
import win_procesa_simulacion

def close_app():
    if data.root:
        data.root.destroy()

if __name__ == '__main__':
    data.root = tk.Tk()
    data.root.protocol('WM_DELETE_WINDOW', close_app)    
    data.root.title('Simulación reavalúo')
    data.root.geometry(reav_config.geometry)

    data.root.grid_columnconfigure(0, weight = 1)
    data.root.grid_rowconfigure(0, weight = 3)
    data.root.grid_rowconfigure(1, weight = 1)

    data.main = tk.Frame(data.root)
    data.main.grid(row = 0, column = 0, sticky = "nesw")
    data.log = tk.Frame(data.root, bg = "gray")
    data.log.grid(row = 1, column = 0, sticky = "nesw")

    menubar = tk.Menu()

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
        command=carga_datos_terreno_predios.carga_datos_terreno_predios
    )
    param_datos_terreno_menu.add_command(
        label='De líneas...',
        command=carga_datos_terreno_lineas.carga_datos_terreno_lineas
    )

    # menu parametros terreno
    param_terreno_menu = tk.Menu(menubar, tearoff=False)
    param_terreno_menu.add_cascade(menu=param_datos_terreno_menu, label='Datos de terreno')
    param_terreno_menu.add_command(
        label='Coeficiente de altura...',
        command=carga_factor_altura.carga_factor_altura
    )
    param_terreno_menu.add_command(
        label='Coeficiente de superficie...',
        command=carga_factor_superficie.carga_factor_superficie
    )
    param_terreno_menu.add_command(
        label='Valores de terreno...',
        command=carga_valores_terreno.carga_valores_terreno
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
        label='Valores de construcción...',
        command=carga_valores_construccion.carga_valores_construccion
    )

    # menu parametros predios
    param_predios_menu = tk.Menu(menubar, tearoff=False)
    param_predios_menu.add_command(
        label='Predios SNE...',
        command=carga_predios_sne.carga_predios_sne
    )
    param_predios_menu.add_command(
        label='Ubicación...',
        command=carga_ubicacion.carga_ubicacion
    )

    # menu simulaciones
    simulacion_menu = tk.Menu(menubar, tearoff=False)
    simulacion_menu.add_command(
        label='Simulaciones realizadas'
    )
    simulacion_menu.add_command(
        label="Simular...",
        command=win_procesa_simulacion.win_procesa_simulacion
    )
    simulacion_menu.add_command(
        label="Exportar a SAS...",
        command=win_exporta_sas.exporta_a_sas
    )

    param_menu.add_cascade(menu=param_terreno_menu, label='De terreno')
    param_menu.add_cascade(menu=param_construccion_menu, label='De construcción')
    param_menu.add_cascade(menu=param_predios_menu, label='De predios')

    menubar.add_cascade(menu=catastro_menu, label='Catastro')
    menubar.add_cascade(menu=param_menu, label='Parámetros')
    menubar.add_cascade(menu=simulacion_menu, label='Simulación')
    data.root.config(menu=menubar)
    data.root.mainloop()
