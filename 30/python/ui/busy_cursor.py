import contextlib

import data

@contextlib.contextmanager
def BusyCursor():
    data.root.config(cursor='watch')
    data.root.update()
    try:
        yield data.root
    finally:
        data.root.config(cursor='')
        data.root.update()
