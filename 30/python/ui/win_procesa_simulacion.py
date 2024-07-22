import tkinter as tk

import reav_config

def win_procesa_simulacion():
    win = tk.Toplevel()
    win.geometry(reav_config.geometry)
    win.title('Simulación')

    win.focus()

if __name__ == '__main__':
    root = tk.Tk()
    root.title('Simulación reavalúo')
    root.geometry(reav_config.geometry)
    root.config(bg='skyblue')

    north_frame = tk.Frame(root, width=500, height='100%')
    north_frame.grid(row=0, column=0, padx=10, pady=5)
    root.mainloop()