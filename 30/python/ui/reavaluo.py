import tkinter as tk

import bd_connection
import carga_valores_terreno
import reav_config

root = None
connection = None

def close_app():
    if connection:
        connection.close()
    if root:
        root.destroy()

if __name__ == '__main__':
    connection = bd_connection.get_connection()

    root = tk.Tk()
    root.protocol("WM_DELETE_WINDOW", close_app)    
    root.title("Simulación reavalúo")
    root.geometry(reav_config.geometry)

    menubar = tk.Menu()

    def messageWindow():
        # create child window
        win = tk.Toplevel(root)
        # display message
        message = "This is the child window"
        tk.Label(win, text=message).pack()
        # quit child window and return to root window
        # the button is optional here, simply use the corner x of the child window
        tk.Button(win, text='OK', command=win.destroy).pack()

    # menu catastro
    catastro_menu = tk.Menu(menubar, tearoff=False)
    catastro_menu.add_command(
        label="Registrar catastro"
    )

    # menu parametros
    param_menu = tk.Menu(menubar, tearoff=False)

    # menu parametros terreno
    param_datos_terreno_menu = tk.Menu(menubar, tearoff=False)
    param_datos_terreno_menu.add_command(
        label="De predios"
    )
    param_datos_terreno_menu.add_command(
        label="De líneas"
    )

    # menu parametros terreno
    param_terreno_menu = tk.Menu(menubar, tearoff=False)
    param_terreno_menu.add_cascade(menu=param_datos_terreno_menu, label="Datos de terreno")
    param_terreno_menu.add_command(
        label="Coeficiente de altura",
        command=messageWindow
    )
    param_terreno_menu.add_command(
        label="Coeficiente de superficie"
    )
    param_terreno_menu.add_command(
        label="Valores de terreno",
        command=carga_valores_terreno.carga_valores_terreno
    )

    # menu parametros construccion
    param_construccion_menu = tk.Menu(menubar, tearoff=False)
    param_construccion_menu.add_command(
        label="Coeficiente comercial"
    )
    param_construccion_menu.add_command(
        label="Coeficiente de depreciación"
    )
    param_construccion_menu.add_command(
        label="Valores de construcción"
    )

    # menu parametros predios
    param_predios_menu = tk.Menu(menubar, tearoff=False)
    param_predios_menu.add_command(
        label="Predios en el reavalúo"
    )
    param_predios_menu.add_command(
        label="Ubicación"
    )

    # menu simulaciones
    simulacion_menu = tk.Menu(menubar, tearoff=False)
    simulacion_menu.add_command(
        label="Simulaciones realizadas"
    )
    simulacion_menu.add_command(
        label="Simular"
    )

    param_menu.add_cascade(menu=param_terreno_menu, label="De terreno")
    param_menu.add_cascade(menu=param_construccion_menu, label="De construcción")
    param_menu.add_cascade(menu=param_predios_menu, label="De predios")

    menubar.add_cascade(menu=catastro_menu, label="Catastro")
    menubar.add_cascade(menu=param_menu, label="Parámetros")
    menubar.add_cascade(menu=simulacion_menu, label="Simulación", command=messageWindow)
    root.config(menu=menubar)
    root.mainloop()
