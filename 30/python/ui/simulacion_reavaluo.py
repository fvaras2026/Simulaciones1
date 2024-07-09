import tkinter as tk

root = tk.Tk()
root.title("Simulación reavalúo")
root.geometry("800x400")

menubar = tk.Menu()

def messageWindow():
    # create child window
    win = tk.Toplevel()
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
param_terreno_menu = tk.Menu(menubar, tearoff=False)
param_terreno_menu.add_command(
    label="Datos de terreno",
    command=messageWindow
)
param_terreno_menu.add_command(
    label="Coeficiente de altura"
)
param_terreno_menu.add_command(
    label="Coeficiente de superficie"
)
param_terreno_menu.add_command(
    label="Valores de terreno"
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