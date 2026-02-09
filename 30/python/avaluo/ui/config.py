import tkinter as tk
from tkinter import ttk

from . import reav_config
from . import win_main

class SeleccionReavaluo(tk.Toplevel):
    def __init__(self, parent):
        super().__init__(parent)
        self.title("Selección de reavalúo")
        self.transient(parent)
        self.grab_set()

        tk.Label(self, text="Reavalúo:").pack(padx=20, pady=(20, 5))

        # Combo box for color selection
        self.reavaluo_combo = ttk.Combobox(self, values=[d['reavaluo'] for d in reav_config.reavaluos])
        self.reavaluo_combo.pack(padx=20, pady=5)
        self.reavaluo_combo.current(reav_config.get_indice_reavaluo_actual())  # Set default selection

        self.reavaluo = None  # Store result here

        # Buttons (OK / Cancel)
        button_frame = tk.Frame(self)
        button_frame.pack(pady=(10, 20))

        ok_button = tk.Button(button_frame, text="OK", width=10, command=self.on_ok)
        ok_button.pack(side="left", padx=5)

        cancel_button = tk.Button(button_frame, text="Cancelar", width=10, command=self.on_cancel)
        cancel_button.pack(side="left", padx=5)

        # Bind Enter to OK and Escape to Cancel
        self.bind('<Return>', lambda event: self.on_ok())
        self.bind('<Escape>', lambda event: self.on_cancel())

        self.protocol('WM_DELETE_WINDOW', self.on_cancel)

        self.wait_window()  # Wait until this window is closed

    def on_ok(self):
        self.reavaluo = self.reavaluo_combo.get()
        self.destroy()

    def on_cancel(self):
        self.reavaluo = None
        self.destroy()

def seleccionar_reavaluo():
    root = win_main.win()
    dialog = SeleccionReavaluo(root)
    if dialog.reavaluo:
        reav_config.set_reavaluo(dialog.reavaluo, root)
