# import threading
import tkinter as tk
from tkinter import messagebox
from tkinter import ttk
import time

import bd_connection
import busy_cursor
import win_main

class Simulacion(tk.Frame):
    def __init__(self, frame=None):
        super().__init__(frame)

        self._content = frame

        self._simulacion_0             = tk.BooleanVar(value=False)
        self._factor_terreno           = tk.DoubleVar( value=1.0)
        self._factor_construccion      = tk.DoubleVar( value=1.0)
        self._calcula_monto_exencion   = tk.BooleanVar(value=False)
        self._monto_exencion           = tk.IntVar()
        self._exencion_plenos_derechos = tk.IntVar(    value=246_304)
        self._tasa                     = tk.DoubleVar( value=1.23)
        self._cuota_base_minima        = tk.IntVar(    value=17_658)
        self._descripcion_simulacion   = tk.StringVar()

        self._param_row = 0

        self.add_param('Simulación 0',
                       ttk.Checkbutton(self._content, variable=self._simulacion_0,           onvalue=True))
        self.add_param('Factor valores terreno',               self._factor_terreno,           justify=tk.RIGHT)
        self.add_param('Factor valores construcción',          self._factor_construccion,      justify=tk.RIGHT)
        self.add_param('Calcula monto de exención',
                       ttk.Checkbutton(self._content, variable=self._calcula_monto_exencion, onvalue=True))
        self.add_param('Monto de exención',                    self._monto_exencion,           justify=tk.RIGHT)
        self.add_param('Monto de exención de plenos derechos', self._exencion_plenos_derechos, justify=tk.RIGHT)
        self.add_param('Tasa',                                 self._tasa,                     justify=tk.RIGHT)
        self.add_param('Cuota base mínima',                    self._cuota_base_minima,        justify=tk.RIGHT)
        self.add_param('Descripción simulación',               self._descripcion_simulacion)
        self.add_param('')

        self._param_row += 2
        
        self._botones = ttk.Frame(self._content)
        self._botones.grid(row=self._param_row, column=0, columnspan=2)
        self.add_boton(0, 0, 'Simular', self.simular)

    def add_param(self, l, o=None, justify=tk.LEFT):
        if isinstance(l, str):
            l = ttk.Label(self._content, text=l+'  ', anchor='e')
        l.grid(row=self._param_row, column=0, sticky='we')

        if isinstance(o, str):
            e = ttk.Entry(self._content, justify=justify)
            e.insert(0, o)
            o = e
        elif isinstance(o, tk.Variable):
            o = ttk.Entry(self._content, textvariable=o, justify=justify)
        if o:
            o.grid(row=self._param_row, column=1, sticky='w')

        self._param_row += 1

    def add_boton(self, row, column, text, command):
        b = ttk.Button(self._botones, text=text, command=command)
        b.grid(row=row, column=column)

    def simular(self):
        try:
            win_main.tkprintln('simulando... ')

            # TODO: obtener parametros iniciales desde BD, tanto para sim 0 como para normal

            nombre_parametros = descripcion = 'SNE 2025'
            if self._descripcion_simulacion.get():
                descripcion = self._descripcion_simulacion.get()
            simulacion0 = self._simulacion_0.get()
            tasa = self._tasa.get()

            if simulacion0:
                nombre_parametros = descripcion = 'SNE 2025, sim 0'
                tasa = 1.23

            '''
            print('- simulación 0:',             simulacion0)
            print('- nombre parámetros:',        nombre_parametros)
            print('- factor terreno:',           self._factor_terreno.get())
            print('- factor construcción:',      self._factor_construccion.get())
            print('- calcula monto exención:',   self._calcula_monto_exencion.get())
            print('- monto exención:',           self._monto_exencion.get())
            print('- exención plenos derechos:', self._exencion_plenos_derechos.get())
            print('- tasa:',                     tasa)
            print('- cuota base mínima:',        self._cuota_base_minima.get())
            print('- descripción simulación:',   descripcion)
            '''

            connection = bd_connection.get_connection()
            with (connection.cursor() as cursor, busy_cursor.BusyCursor()):

                cursor.execute('select max(id) from avaluo30.tarea')
                id_tarea = cursor.fetchone()[0]

                # esto no esta funcionando, la salida ocurre al finalizar el procedimiento almacenado,
                # no se por que, por el momento omitimos la salida detallada de _print_output
                # t = threading.Thread(target=_print_output, args=(id_tarea, ), daemon=True)
                # t.start()

                cursor.callproc('avaluo30.simula',  # procedimiento
                                (nombre_parametros,
                                 tasa,
                                 descripcion,
                                )
                ) 

                # por algun motivo, el join() impide que se realice el print en _out
                # t.join()

                win_main.tkprintln('simulación finalizada')

            '''
            # TODO: obtener id de simulacion realizada
            id_simulacion = 398

            tree = ttk.Treeview(self.master, 
                                columns=['a', 'b', 'c'], 
                                height=3,
                                show='headings')
            tree.insert("", tk.END, values=[10, 20, 30])
            tree.grid(row=100, column=0)
            print('treeview creado')
            '''

        except Exception as e:
            messagebox.showerror("Error en parámetros de simulación", e, parent=self) 


def _print_output(id_tarea):
    sql = r'''select id, cod_comuna, tarea 
                from avaluo30.tarea 
               where id > %s 
                 and tarea in ('calcula_avaluo_total',
                               'calcula_avaluo_exento',
                               'calcula_cuota_semestral',
                               'simulacion finalizada'
                              )
               order by id'''
    with bd_connection.get_new_connection() as connection:
        connection.start_transaction(consistent_snapshot=False,
                                     isolation_level='READ COMMITTED',
                                     readonly=True)
        with connection.cursor() as cursor:
            # cursor.execute('SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;')
            # print('READ COMMITTED')
            while True:
                cursor.execute(sql, (id_tarea, ))
                row = None
                for row in cursor:
                    if row[1]:
                        print(f'{row[2]} (comuna={row[1]})')
                        win_main.tkprintln(f'{row[2]} (comuna={row[1]})')
                    id_tarea = row[0]
                connection.commit()

                if row and row[2] == 'simulacion finalizada':
                    return

                time.sleep(2)

    '''
    while True:
        with bd_connection.get_new_connection() as connection:
            print('conexion temporal', id(connection))
            with connection.cursor() as cursor:
                print('cursor creado')
                # cursor.execute('SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;')
                # print('READ COMMITTED')
                cursor.execute(sql, (id_tarea, ))
                print('query ejecutada')
                for row in cursor:
                    win_main.tkprintln(f'{row[2]} (comuna={row[1]})')
                    print(f'{row[2]} (comuna={row[1]})')
                    id_tarea = row[0]
                print('print ejecutado')
                connection.commit() # default isolation level es repeteable read
                print('commit ejecutado')
                time.sleep(2)
                print('espera lista')
    '''

def win_procesa_simulacion():
    win_main.clear()
    Simulacion(win_main.mainframe())


if __name__ == '__main__':
    myapp = Simulacion()
    myapp.mainloop()

    '''
    root = tk.Tk()
    root.title('Simulación reavalúo')
    root.geometry(reav_config.geometry)
    root.config(bg='skyblue')

    north_frame = tk.Frame(root, width=500, height='100%')
    north_frame.grid(row=0, column=0, padx=10, pady=5)
    root.mainloop()
    '''
