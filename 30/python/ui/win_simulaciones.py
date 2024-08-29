from tkinter import ttk
import tkinter as tk

import busy_cursor
import reav_config
import win_main

from bd.bd_connection import get_connection
from bd import dao_simulacion

def win_simulaciones():
    win_main.clear()
    with get_connection() as connection:
        with (connection.cursor() as cursor, busy_cursor.BusyCursor()):
            _win_simulaciones(connection, cursor)

def _win_simulaciones(connection, cursor):
    frame = win_main.mainframe()
    ttk.Label(frame, text='Simulaciones').pack(anchor='w')

    columns = {'id':                 {'width':  40, 'anchor': tk.E}, 
               'descripción':        {'width': 300, 'anchor': tk.W},
               'moneda EAC':                  {'width':  40, 'anchor': tk.E}, 
               'moneda simulación':           {'width':  40, 'anchor': tk.E}, 
               'factor terreno':              {'width':  40, 'anchor': tk.E}, 
               'factor construcción':         {'width':  40, 'anchor': tk.E}, 
               'tasa':                        {'width':  40, 'anchor': tk.E}, 
               '# predios':                   {'width':  40, 'anchor': tk.E}, 
               'avalúo terreno (vig)':        {'width':  40, 'anchor': tk.E}, 
               'avalúo construcción (vig)':   {'width':  40, 'anchor': tk.E}, 
               'avalúo total (vig)':          {'width':  40, 'anchor': tk.E}, 
               'avalúo exento (vig)':         {'width':  40, 'anchor': tk.E}, 
               'avalúo terreno (sim)':        {'width':  40, 'anchor': tk.E}, 
               'avalúo construccion (sim)':   {'width':  40, 'anchor': tk.E}, 
               'avalúo bienes comunes (sim)': {'width':  40, 'anchor': tk.E}, 
               'avalúo total (sim)':          {'width':  40, 'anchor': tk.E}, 
               'avalúo exento (sim)':         {'width':  40, 'anchor': tk.E}, 
              }

    tree = ttk.Treeview(frame, 
                        columns=tuple(columns.keys()), 
                        height=3,
                        show='headings')
    for col, valores in columns.items():
        tree.heading(col, text=col, anchor=valores['anchor'])
        tree.column(col, anchor=valores['anchor'], width=valores['width'], minwidth=10, stretch=tk.YES)

    for s in dao_simulacion.get_simulaciones(cursor, reav_config.eac):
        print(s)
        tree.insert('', tk.END, values=s.values())
    tree.pack(anchor=tk.W)

