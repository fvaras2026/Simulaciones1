import pandas as pd

def read_factor_altura(filename='BRSIMALTURA.txt'):
    df = pd.read_fwf(filename, widths=[5, 6, 3, 3, 3], header=None)
    df.columns = ['comuna', 'ah', 'piso_desde', 'piso_hasta', 'factor_altura']
    df.factor_altura /= 100
    return df

def read_factor_superficie(filename='BRSIMCOEFSUP.txt'):
    df = pd.read_fwf(filename, widths=[5, 6, 9, 9, 4], header=None)
    df.columns = ['comuna', 'ah', 'superficie_desde', 'superficie_hasta', 'factor_superficie']
    df.factor_superficie /= 100
    return df

def read_datos_terreno_predio(filename='BRSIMPLAPRED.txt'):
    df = pd.read_fwf(filename, widths=[5, 5, 5, 6, 4, 4, 2], header=None)
    df.columns = ['comuna', 'manzana', 'predio', 'ah', 'factor_guia_terreno', 'factor_excepcion', 'cod_excepcion']
    df.factor_guia_terreno /= 100
    df.factor_excepcion /= 100
    return df
