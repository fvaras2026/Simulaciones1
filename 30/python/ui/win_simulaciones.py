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

    def fnc_moneda(moneda):
        if isinstance(moneda, int):
            moneda = str(moneda)
        return moneda[:-1] + '/' + moneda[-1:]
    
    columns = {'id':                          {'width':  20, 'anchor': tk.E}, 
               'descripción':                 {'width': 100, 'anchor': tk.W},
               'moneda EAC':                  {'width':  80, 'anchor': tk.E, 'format': fnc_moneda}, 
               'moneda simulación':           {'width': 130, 'anchor': tk.E, 'format': fnc_moneda}, 
               'factor terreno':              {'width': 100, 'anchor': tk.E}, 
               'factor construcción':         {'width': 120, 'anchor': tk.E}, 
               'tasa':                        {'width':  40, 'anchor': tk.E}, 
               '# predios':                   {'width':  70, 'anchor': tk.E}, 
               'avalúo terreno (vig)':        {'width': 100, 'anchor': tk.E}, 
               'avalúo construcción (vig)':   {'width': 100, 'anchor': tk.E}, 
               'avalúo total (vig)':          {'width': 100, 'anchor': tk.E}, 
               'avalúo exento (vig)':         {'width': 100, 'anchor': tk.E}, 
               'avalúo terreno (sim)':        {'width': 100, 'anchor': tk.E}, 
               'avalúo construccion (sim)':   {'width': 100, 'anchor': tk.E}, 
               'avalúo bienes comunes (sim)': {'width': 100, 'anchor': tk.E}, 
               'avalúo total (sim)':          {'width': 100, 'anchor': tk.E}, 
               'avalúo exento (sim)':         {'width': 100, 'anchor': tk.E}, 
              }

    tree = ttk.Treeview(frame, 
                        columns=tuple(columns.keys()), 
                        height=3,
                        show='headings')
    for col, valores in columns.items():
        tree.heading(col, text=col, anchor=valores['anchor'])
        tree.column(col, anchor=valores['anchor'], width=valores['width'], minwidth=10, stretch=tk.YES)

    format = {int: '{:,}', float: '{:2.3%}'}
    for s in dao_simulacion.get_simulaciones(connection, cursor, reav_config.eac):
        values = []
        for col, v in zip(columns.values(), s.values()):
            fnc = col.get('format')
            if fnc:
                v = fnc(v)
            else:
                f = format.get(type(v))
                if (f):
                    v = f.format(v)
            values.append(v)
        # tree.insert('', tk.END, values=[format.get(type(v)).format(v) if format.get(type(v)) else v for v in s.values()])
        tree.insert('', tk.END, values=values)
    tree.pack(anchor=tk.W)

