from tkinter import ttk
import tkinter as tk

from bd.bd_connection import get_connection
from .dao import dao_simulacion
from . import busy_cursor
from . import reav_config
from . import win_main

def win_simulaciones():
    win_main.clear()
    with get_connection() as connection:
        with (connection.cursor() as cursor, busy_cursor.BusyCursor()):
            _win_simulaciones(connection, cursor)

def _win_simulaciones(connection, cursor):
    simulaciones = dao_simulacion.get_simulaciones(connection, cursor, reav_config.eac, as_dict=False)

    frame = win_main.mainframe()
    ttk.Label(frame, text='Simulaciones').pack(anchor='w')

    def fnc_moneda(moneda):
        if isinstance(moneda, int):
            moneda = str(moneda)
        return moneda[:-1] + '/' + moneda[-1:]
    
    columns = {'id sim':                      {'width':  50, 'anchor': tk.E}, 
               'descripción':                 {'width': 100, 'anchor': tk.W},
               'moneda EAC':                  {'width':  80, 'anchor': tk.E, 'format': fnc_moneda}, 
               'moneda simulación':           {'width': 130, 'anchor': tk.E, 'format': fnc_moneda}, 
               'factor terreno':              {'width': 100, 'anchor': tk.E}, 
               'factor construcción':         {'width': 120, 'anchor': tk.E}, 
               'tasa':                        {'width':  40, 'anchor': tk.E}, 
               '# predios':                   {'width':  70, 'anchor': tk.E}, 
               '# predios afectos (vig)':     {'width': 130, 'anchor': tk.E}, 
               '% predios afectos (vig)':     {'width': 130, 'anchor': tk.E}, 
               '# predios afectos (sim)':     {'width': 130, 'anchor': tk.E}, 
               '% predios afectos (sim)':     {'width': 130, 'anchor': tk.E}, 
              }

    _add_treeview(frame, columns, simulaciones)

    ttk.Label(frame, text='Avalúo').pack(anchor='w')

    columns = {'id sim':                      {'width':  50, 'anchor': tk.E}, 
               'avalúo terreno (vig)':        {'width': 130, 'anchor': tk.E}, 
               'avalúo construcción (vig)':   {'width': 150, 'anchor': tk.E}, 
               'avalúo total (vig)':          {'width': 130, 'anchor': tk.E}, 
               'avalúo exento (vig)':         {'width': 130, 'anchor': tk.E}, 
               'avalúo terreno (sim)':        {'width': 130, 'anchor': tk.E}, 
               'avalúo construccion (sim)':   {'width': 150, 'anchor': tk.E}, 
               'avalúo bienes comunes (sim)': {'width': 170, 'anchor': tk.E}, 
               'avalúo total (sim)':          {'width': 130, 'anchor': tk.E}, 
               'avalúo exento (sim)':         {'width': 130, 'anchor': tk.E}, 
               '% variación avalúo total':    {'width': 140, 'anchor': tk.E}, 
               '% variación avalúo exento':   {'width': 150, 'anchor': tk.E}, 
              }
    
    _add_treeview(frame, columns, [row[0:1] + row[12:] for row in simulaciones])

    ttk.Label(frame, text='Giro').pack(anchor='w')

    columns = {'id sim':                      {'width':  50, 'anchor': tk.E}, 
               'cuota comparación':           {'width': 130, 'anchor': tk.E}, 
               'cuota neta 1':                {'width': 130, 'anchor': tk.E}, 
               '% variación giro':            {'width': 130, 'anchor': tk.E}, 
               '# predios alza gradual':      {'width': 130, 'anchor': tk.E}, 
               '% predios alza gradual':      {'width': 130, 'anchor': tk.E}, 
              }

    _add_treeview(frame, columns, [row[0:1] + row[23:] for row in simulaciones])

def _add_treeview(frame, columns, simulaciones):
    tree = ttk.Treeview(frame, 
                        columns=tuple(columns.keys()), 
                        height=3,
                        show='headings')
    for col, valores in columns.items():
        tree.heading(col, text=col, anchor=valores['anchor'])
        tree.column(col, anchor=valores['anchor'], width=valores['width'], minwidth=10, stretch=tk.YES)

    format = {int: '{:,}', float: '{:2.3%}'}
    for row in simulaciones:
        values = []
        # for col, v in zip(columns.values(), s.values()):
        for col, v in zip(columns.values(), row):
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

