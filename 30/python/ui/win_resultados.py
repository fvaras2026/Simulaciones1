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
    sql = '''
           select p.id, p.fecha_creacion, p.descripcion, count(*)
             from av30_proceso.param_compuesto p
             join {} v on v.id_param = coalesce(p.id_ref, p.id)
            where p.nombre = %s
              and p.id = %s
            group by 1, 2, 3
          '''
    connection = bd_connection.get_connection()

    def agrega_param(id_param, row):
        cursor.execute(sql.format(tabla_param), (nombre_param, id_param))
        row.extend(cursor.fetchone())
        row[4] = "{:,}".format(row[4])
        param.append(row)

    id_param_viejo, id_param_nuevo = result
    with connection.cursor() as cursor:
        if id_param_viejo:
            row = ['anterior']
            agrega_param(id_param_viejo, row)

        row = ['nuevo']
        agrega_param(id_param_nuevo, row)

    # los que estan en uno y no en otro
    # TODO: incorporar nombres en parametros!
    sql = '''
          select count(*)
            from av30_param_terreno.valor_terreno v1
            left join av30_param_terreno.valor_terreno v2
                  on v2.id_param = %s
             and v2.cod_comuna = v1.cod_comuna
             and v2.cod_ah = v1.cod_ah
           where v1.id_param = %s
             and v2.id_param is null
          '''

    # los que se mantienen y los que cambian
    sql = '''
          select sum(case when coalesce(v1.valor, 0) =  coalesce(v2.valor, 0) then 1 else 0 end) as iguales,
                 sum(case when coalesce(v1.valor, 0) <> coalesce(v2.valor, 0) then 1 else 0 end) as distintos
            from av30_param_terreno.valor_terreno v1
            join av30_param_terreno.valor_terreno v2
                  on v2.id_param = %s
                 and v2.cod_comuna = v1.cod_comuna
                 and v2.cod_ah = v1.cod_ah
           where v1.id_param = %s
          '''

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
