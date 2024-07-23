import tkinter as tk
from tkinter import ttk

import data
import reav_config

class Simulacion(tk.Frame):
    def __init__(self, master=None):
        super().__init__(master)

        self.master.title('Simulación')
        self.master.geometry(reav_config.geometry)

        self._content = ttk.Frame(self.master, borderwidth=10)
        # param = ttk.Frame(self._content, borderwidth=5, relief="ridge", width=200, height=100)

        self._calcula_monto_exencion = tk.BooleanVar(value=True)
        # self._factor_terreno = tk.DoubleVar(value=1.0)
        self._factor_terreno = ttk.Entry(self._content)

        self._content.grid(sticky='w', column=0, row=0)
        self._param_row = 0

        self.add_param('Factor valores terreno', self._factor_terreno)
                       # ttk.Entry(self._content, variable=self._factor_terreno))
        self.add_param('Factor valores construcción',          '1.0')
        self.add_param('Calcula monto de exención',
                       ttk.Checkbutton(self._content, variable=self._calcula_monto_exencion, onvalue=True))
        self.add_param('Monto de exención',                    '')
        self.add_param('Monto de exención de plenos derechos', '')
        self.add_param('Tasa',                                 '')
        self.add_param('Cuota base mínima',                    '')
        self.add_param('Descripción simulación',               '')
        self.add_param('')

        self._param_row += 2
        
        self._botones = ttk.Frame(self._content)
        self._botones.grid(row=self._param_row, column=0, columnspan=2)
        self.add_boton(0, 0, 'Simular', self.simular)
        self.add_boton(0, 1, 'Cerrar',  self.master.destroy)

        # self.add_param(b)

    def add_param(self, l, o=None):
        if isinstance(l, str):
            l = ttk.Label(self._content, text=l+'  ', anchor='e')
        l.grid(row=self._param_row, column=0, sticky='we')

        if isinstance(o, str):
            o = ttk.Entry(self._content)
        if o:
            o.grid(row=self._param_row, column=1, sticky='w')

        self._param_row += 1

    def add_boton(self, row, column, text, command):
        b = ttk.Button(self._botones, text=text, command=command)
        b.grid(row=row, column=column)

    def simular(self):
        print('simulando...')
        print('factor terreno:', self._factor_terreno.get())
        print('calcula monto exención:', self._calcula_monto_exencion.get())


def win_procesa_simulacion():
    win = tk.Toplevel(data.root)
    Simulacion(win)
    win.focus()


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
