# mmap for same-length replacements only
import mmap

def corrige_sep_descimales(ruta_archivo: str, antiguo: str, nuevo: str) -> None:
    '''Corrige un archivo reemplazando todas las ocurrencias de una cadena por otra.
    Solo funciona si las cadenas tienen la misma longitud.

    Args:
        ruta_archivo (str): Ruta del archivo a corregir.
        antiguo (str): Cadena antigua a buscar.
        nuevo (str): Cadena nueva para reemplazar.
    '''
    if len(antiguo) != len(nuevo):
        raise ValueError("Las cadenas 'antiguo' y 'nuevo' deben tener la misma longitud.")

    with open(ruta_archivo, 'r+b') as f:
        mm = mmap.mmap(f.fileno(), 0)
        i = mm.find(antiguo.encode('utf-8'))
        while i != -1:
            mm[i:i+len(antiguo)] = nuevo.encode('utf-8')
            i = mm.find(antiguo.encode('utf-8'), i + len(nuevo))
        mm.flush()
        mm.close()

if __name__ == '__main__':
    import sys
    corrige_sep_descimales(
        ruta_archivo=sys.argv[1],
        antiguo='.',
        nuevo=','
    )