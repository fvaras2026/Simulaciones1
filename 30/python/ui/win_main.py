import tkinter as tk

_win        = None
_main_frame = None
_out_frame  = None

def init(win):
    global _win, _main_frame, _out_frame
    
    _win = win
    _main_frame = tk.Frame(_win)
    _main_frame.grid(row = 0, column = 0, sticky = "nesw")
    _out_frame = tk.Frame(_win, bg = "gray")
    _out_frame.grid(row = 1, column = 0, sticky = "nesw")

def clear():
    _clear_frame(_main_frame)

def destroy():
    if _win:
        _win.destroy()

def mainframe():
    return _main_frame

def win():
    return _win

def _clear_frame(frame):
    # Iterate through every widget inside the frame
    for widget in frame.winfo_children():
        widget.destroy()  # deleting widget
