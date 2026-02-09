from tkinter import ttk
import tkinter as tk

from . import win_main

def win_carga_parametros_result(titulo, archivo, result_carga_param, alias=None, format=None, anchor=None):
    win_main.clear()
    frame = win_main.mainframe()
    ttk.Label(frame, text=titulo).pack(anchor='w')
    ttk.Label(frame, text=f'Archivo ingresado: {archivo}').pack(anchor='w')

    add_tabla_resumen(frame, result_carga_param)

    add_tabla_eliminados(frame, result_carga_param, alias, format, anchor)

    add_tabla_agregados(frame, result_carga_param, alias, format, anchor)

    add_tabla_modificados(frame, result_carga_param, alias, format, anchor)

def add_tabla_resumen(frame, result_carga_param):
    ttk.Label(frame, text='Resumen de datos ingresados:').pack(anchor='w')
    columns = {'anterior/nuevo':     {'width': 100, 'anchor': tk.W}, 
               'id':                 {'width':  40, 'anchor': tk.E}, 
               'fecha creación':     {'width': 130, 'anchor': tk.W},
               'descripción':        {'width': 300, 'anchor': tk.W},
               '# registros':        {'width': 100, 'anchor': tk.E},
               '# reg iguales':      {'width': 100, 'anchor': tk.E},
               '# reg eliminados':   {'width': 100, 'anchor': tk.E},
               '# reg agregados':    {'width': 100, 'anchor': tk.E},
               '# reg modificados':  {'width': 110, 'anchor': tk.E},
              }
    param = []
    if result_carga_param.id_param_viejo:
        param.append(['anterior', 
                        result_carga_param.id_param_viejo, 
                        result_carga_param.param_viejo['fecha_creacion'],
                        result_carga_param.param_viejo['descripcion'],
                        '{:,}'.format(result_carga_param.param_viejo['num_registros']),
                        '{:,}'.format(result_carga_param.num_registros_iguales),
                        '{:,}'.format(result_carga_param.num_registros_eliminados),
                        '',
                        '{:,}'.format(result_carga_param.num_registros_modificados),
                        ])
    param.append(['nuevo', 
                    result_carga_param.id_param_nuevo, 
                    result_carga_param.param_nuevo['fecha_creacion'],
                    result_carga_param.param_nuevo['descripcion'],
                    '{:,}'.format(result_carga_param.param_nuevo['num_registros']),
                    '{:,}'.format(result_carga_param.num_registros_iguales),
                    '',
                    '{:,}'.format(result_carga_param.num_registros_agregados),
                    '{:,}'.format(result_carga_param.num_registros_modificados),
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

def add_tabla_eliminados(frame, result_carga_param, alias, format, anchor):
    label = 'Registros eliminados ({:,}):'.format(result_carga_param.num_registros_eliminados)
    add_tabla_agregados_eliminados(frame, result_carga_param, alias, format, anchor, label, result_carga_param.registros_eliminados)

def add_tabla_agregados(frame, result_carga_param, alias, format, anchor):
    label = 'Registros agregados ({:,}):'.format(result_carga_param.num_registros_agregados)
    add_tabla_agregados_eliminados(frame, result_carga_param, alias, format, anchor, label, result_carga_param.registros_agregados)

def add_tabla_agregados_eliminados(frame, result_carga_param, alias, format, anchor, label, registros):
    if registros is None:
        return

    ttk.Label(frame, text=label).pack(anchor='w')
    columns_bd = result_carga_param.llave
    columns = [alias[l] if alias and alias.get(l) else l for l in result_carga_param.llave]
    if result_carga_param.valores:
        columns_bd += result_carga_param.valores
        for v in result_carga_param.valores:
            columns.append(alias[v] if alias and alias.get(v) else v)
    tvframe = tk.Frame(frame)
    tvframe.pack(anchor=tk.W)
    tree = ttk.Treeview(tvframe, 
                        columns=[' '] + columns, # columna inicial muestra # de modificacion
                        height=6,
                        show='headings')
    scrollbar = ttk.Scrollbar(tvframe, orient='vertical', command=tree.yview)
    tree.configure(yscrollcommand=scrollbar.set)
    scrollbar.pack(side='right', fill='y')

    # heading columna inicial, muestra # de modificacion
    tree.heading(' ', text=' ', anchor=tk.E)
    tree.column(' ', anchor=tk.E, width=40, minwidth=40, stretch=tk.NO)

    # headings columnas de base de datos
    for col, col_bd in zip(columns, columns_bd):
        a = anchor[col_bd] if anchor and anchor.get(col_bd) else tk.W
        tree.heading(col, text=col, anchor=a)
        tree.column(col, anchor=a, width=150, minwidth=40, stretch=tk.YES)

    # registros
    for r, row in enumerate(registros):
        registro = row
        if format:
            registro = []
            for i, e in enumerate(row):
                f = format.get(columns_bd[i])
                if e:
                    if f:
                        e = f(e)
                else:
                    e = ''
                registro.append(e)
        tree.insert('', tk.END, values=[r+1] + [(e if e else '') for e in registro]) # columna inicial muestra # de modificacion

    tree.pack(anchor=tk.W)

def add_tabla_modificados(frame, result_carga_param, alias, format, anchor):
    if result_carga_param.registros_modificados is None:
        return

    label = 'Registros modificados ({:,}):'.format(result_carga_param.num_registros_modificados)
    ttk.Label(frame, text=label).pack(anchor='w')
    columns_bd = [l for l in result_carga_param.llave]
    columns = [alias[l] if alias and alias.get(l) else l for l in result_carga_param.llave]
    if result_carga_param.valores:
        for v in result_carga_param.valores:
            columns_bd.append(v)
            columns.append(f'{alias[v] if alias and alias.get(v) else v} (anterior)')
            columns_bd.append(v)
            columns.append(f'{alias[v] if alias and alias.get(v) else v} (nuevo)')
    tvframe = tk.Frame(frame)
    tvframe.pack(anchor=tk.W)
    tree = ttk.Treeview(tvframe, 
                        columns=[' '] + columns, # columna inicial muestra # de modificacion
                        height=10,
                        show='headings')
    scrollbar = ttk.Scrollbar(tvframe, orient='vertical', command=tree.yview)
    tree.configure(yscrollcommand=scrollbar.set)
    scrollbar.pack(side='right', fill='y')

    # heading columna inicial, muestra # de modificacion
    tree.heading(' ', text=' ', anchor=tk.E)
    tree.column(' ', anchor=tk.E, width=40, minwidth=40, stretch=tk.NO)

    # headings columnas de base de datos
    for col, col_bd in zip(columns, columns_bd):
        a = anchor[col_bd] if anchor and anchor.get(col_bd) else tk.W
        tree.heading(col, text=col, anchor=a)
        tree.column(col, anchor=a, width=150, minwidth=40, stretch=tk.YES)
    
    # registros modificados
    for r, row in enumerate(result_carga_param.registros_modificados):
        registro = list(row)
        if format:
            registro = []
            for i, e in enumerate(row):
                f = format.get(columns_bd[i])
                registro.append(f(e) if f else e)
        tree.insert('', tk.END, values=[r+1] + registro) # columna inicial muestra # de modificacion

    tree.pack(anchor=tk.W)
