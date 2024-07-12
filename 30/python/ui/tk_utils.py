from tkinter import ttk
import tkinter as tk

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

if __name__ == '__main__':
    root = tk.Tk()
    columns = {"id":    tk.W, 
               "fname": tk.W, 
               "lname": tk.W,
              }
    data = [
        [1, 'hola', 'chao'],
        [2, 'x', 'y'],
        [10, 'ccc', 'ddd']
    ]
    tree = crea_treeview(root, columns, data)
    root.mainloop()