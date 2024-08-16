from tkinter import ttk
import tkinter as tk

import reav_config
import win_main

def win_resultados(titulo, archivo, estadistica, alias=None, format=None):
    win_main.clear()
    frame = win_main.mainframe()
    ttk.Label(frame, text=titulo).pack(anchor='w')
    ttk.Label(frame, text=f'Archivo ingresado: {archivo}').pack(anchor='w')

    ttk.Label(frame, text='')
    ttk.Label(frame, text='Resumen de datos ingresados:').pack(anchor='w')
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
                        '{:,}'.format(estadistica.param_viejo['num_registros']),
                        '{:,}'.format(estadistica.num_registros_eliminados),
                        '{:,}'.format(estadistica.num_registros_iguales),
                        '{:,}'.format(estadistica.num_registros_diferentes),
                        ])
    param.append(['nuevo', 
                    estadistica.id_param_nuevo, 
                    estadistica.param_nuevo['fecha_creacion'],
                    estadistica.param_nuevo['descripcion'],
                    '{:,}'.format(estadistica.param_nuevo['num_registros']),
                    '{:,}'.format(estadistica.num_registros_nuevos),
                    '{:,}'.format(estadistica.num_registros_iguales),
                    '{:,}'.format(estadistica.num_registros_diferentes),
                    ])
    tree = ttk.Treeview(frame, 
                        columns=[c for c in columns.keys()], 
                        height=3,
                        show='headings')
    for col, valores in columns.items():
        tree.heading(col, text=col, anchor=valores['anchor'])
        tree.column(col, anchor=valores['anchor'], width=valores['width'], minwidth=10, stretch=tk.YES)
    for row in param:
        tree.insert('', tk.END, values=row)
    tree.pack(anchor=tk.W)

    ttk.Label(frame, text='')
    ttk.Label(frame, text='Registros modificados:').pack(anchor='w')
    columns = [alias[l] if alias and alias.get(l) else l for l in estadistica.llave]
    for v in estadistica.valores:
        columns.append(f'{alias[v] if alias and alias.get(v) else v} (anterior)')
        columns.append(f'{alias[v] if alias and alias.get(v) else v} (nuevo)')
    tvframe = tk.Frame(frame)
    tvframe.pack(anchor=tk.W)
    tree = ttk.Treeview(tvframe, 
                        columns=columns, 
                        height=10,
                        show='headings')
    scrollbar = ttk.Scrollbar(tvframe, orient='vertical', command=tree.yview)
    tree.configure(yscrollcommand=scrollbar.set)
    scrollbar.pack(side='right', fill='y')
    for col in columns:
        tree.heading(col, text=col, anchor=tk.W)
        tree.column(col, anchor=tk.W, width=150, minwidth=40, stretch=tk.YES)
    for row in estadistica.registros_modificados:
        tree.insert('', tk.END, values=row)
    tree.pack(anchor=tk.W)
