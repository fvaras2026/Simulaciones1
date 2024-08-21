from tkinter import ttk
import tkinter as tk

import reav_config
import win_main

def win_simulaciones():
    win_main.clear()
    frame = win_main.mainframe()
    ttk.Label(frame, text='Simulaciones').pack(anchor='w')

    columns = {'id':                 {'width':  40, 'anchor': tk.E}, 
               'descripción':        {'width': 300, 'anchor': tk.W},
               'tasa':               {'width':  40, 'anchor': tk.E},
              }

    tree = ttk.Treeview(frame, 
                        columns=tuple(columns.keys()), 
                        height=3,
                        show='headings')
    for col, valores in columns.items():
        tree.heading(col, text=col, anchor=valores['anchor'])
        tree.column(col, anchor=valores['anchor'], width=valores['width'], minwidth=10, stretch=tk.YES)
    # for row in param:
    #     tree.insert('', tk.END, values=row)
    tree.insert('', tk.END, values=['1', 'sim 1', 1.23])
    tree.pack(anchor=tk.W)

