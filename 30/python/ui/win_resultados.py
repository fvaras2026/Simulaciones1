from tkinter import ttk
import tkinter as tk

import bd_connection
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

def win_resultados(titulo, result, tabla_param, nombre_param):
    if not result: return

    win = tk.Toplevel(data.root)
    win.geometry(reav_config.geometry)
    win.title(titulo)

    columns = {'anterior/nuevo': {'width': 100, 'anchor': tk.W}, 
               'id':             {'width':  40, 'anchor': tk.E}, 
               'fecha creación': {'width': 130, 'anchor': tk.W},
               '# elementos':    {'width':  80, 'anchor': tk.E},
               'descripción':    {'width': 300, 'anchor': tk.W},
              }

    param = []
    sql = '''
           select p.id, p.fecha_creacion, count(*), p.descripcion
             from av30_proceso.param_compuesto p
             join {} v on v.id_param = coalesce(p.id_ref, p.id)
            where p.nombre = %s
              and p.id = %s
            group by 1, 2, 4
          '''
    connection = bd_connection.get_connection()

    def agrega_param(id_param, row):
        cursor.execute(sql.format(tabla_param), (nombre_param, id_param))
        row.extend(cursor.fetchone())
        row[3] = "{:,}".format(row[3])
        param.append(row)

    with connection.cursor() as cursor:
        if result[0]:
            row = ['anterior']
            agrega_param(result[0], row)

        row = ['nuevo']
        agrega_param(result[1], row)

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
