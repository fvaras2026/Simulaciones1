import tkinter as tk
import tkinter.scrolledtext as st 

_win        = None
_main_frame = None
_out_frame  = None
_out        = None

def init(win):
    global _win, _main_frame, _out_frame, _out
    
    _win = win
    _main_frame = tk.Frame(_win)
    _main_frame.grid(row = 0, column = 0, sticky = "nesw")
    _out_frame = tk.Frame(_win, bg = "gray")
    _out_frame.grid(row = 1, column = 0, sticky = "esw")
    # _out = st.ScrolledText(_out_frame, width = 150, height = 10, font = ("Times New Roman", 15))
    _out = st.ScrolledText(_out_frame, width = 150, height = 10)
    # _out.pack(expand=True, fill='both')
    _out.grid(column=0, padx=0, pady=0)

def clear():
    _clear_frame(_main_frame)

def destroy():
    if _win:
        _win.destroy()

def mainframe():
    return _main_frame

def win():
    return _win

_maxlines = 11
_nl = False

def tkprint(s):
    global _nl
    print('print')
    numlines = int(_out.index('end - 1 line').split('.')[0])
    _out['state'] = 'normal'
    if _nl:
        numlines += 1
    if numlines == _maxlines:
        print('delete linea 1')
        _out.delete(1.0, 2.0)
    if _nl:
        print('NL')
        _out.insert('end', '\n')
    print(s)
    _out.insert('end', s)
    _out['state'] = 'disabled'
    _nl = False

def tkprintln(s=None):
    global _nl
    print('println')
    _out['state'] = 'normal'
    if s:
        tkprint(s)
    _nl = True
    _out['state'] = 'disabled'

def _clear_frame(frame):
    # Iterate through every widget inside the frame
    for widget in frame.winfo_children():
        widget.destroy()  # deleting widget
