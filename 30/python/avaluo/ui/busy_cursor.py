import contextlib

from . import win_main

@contextlib.contextmanager
def BusyCursor():
    win = win_main.win()
    win.config(cursor='watch')
    win.update()
    try:
        yield win
    finally:
        win.config(cursor='')
        win.update()
