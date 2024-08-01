from tkinter import ttk
import tkinter as tk

import data
import reav_config

def crea_treeview(parent, columns, data):
    tree = ttk.Treeview(parent, 
                        columns=[c for c in columns.keys()], 
                        height=3,
                        show='headings')
    for col, valores in columns.items():
        tree.heading(col, text=col, anchor=valores['anchor'])
        tree.column(col, anchor=valores['anchor'], width=valores['width'], minwidth=10, stretch=tk.YES)
    for row in data:
        tree.insert("", tk.END, values=row)
    # tree.grid(row=1, column=0, columnspan=2)
    tree.pack()
    return tree

def win_resultados(titulo, estadistica):
    win = tk.Toplevel(data.root)
    win.geometry(reav_config.geometry)
    win.title(titulo)

    columns = {'anterior/nuevo':     {'width': 100, 'anchor': tk.W}, 
               'id':                 {'width':  40, 'anchor': tk.E}, 
               'fecha creación':     {'width': 130, 'anchor': tk.W},
               'descripción':        {'width': 300, 'anchor': tk.W},
               '# registros':        {'width': 100, 'anchor': tk.E},
               '# reg particulares': {'width': 100, 'anchor': tk.E},
               '# reg iguales':      {'width': 100, 'anchor': tk.E},
               '# reg diferentes':   {'width': 100, 'anchor': tk.E},
              }

    param = []

    if estadistica.id_param_viejo:
        param.append(['anterior', 
                        estadistica.id_param_viejo, 
                        estadistica.param_viejo['fecha_creacion'],
                        estadistica.param_viejo['descripcion'],
                        estadistica.param_viejo['num_registros'],
                        estadistica.num_registros_eliminados,
                        estadistica.num_registros_iguales,
                        estadistica.num_registros_diferentes,
                        ])

    param.append(['nuevo', 
                    estadistica.id_param_nuevo, 
                    estadistica.param_nuevo['fecha_creacion'],
                    estadistica.param_nuevo['descripcion'],
                    estadistica.param_nuevo['num_registros'],
                    estadistica.num_registros_nuevos,
                    estadistica.num_registros_iguales,
                    estadistica.num_registros_diferentes,
                    ])

    tree = crea_treeview(win, columns, param)
    win.focus()


if __name__ == '__main__':
    root = tk.Tk()
    columns = {"id":    {'width': 100, 'anchor': tk.W}, 
               "fname": {'width': 100, 'anchor': tk.W}, 
               "lname": {'width': 100, 'anchor': tk.W},
              }
    data = [
        [ 1, 'hola', 'chao'],
        [ 2, 'x',    'y'],
        [10, 'ccc',  'ddd']
    ]
    tree = crea_treeview(root, columns, data)
    root.mainloop()
