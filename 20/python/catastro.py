import pandas as pd

def read_bienes_comunes(filename='bienes_comunes.csv'):
    df = pd.read_csv(filename, delimiter='|')
    return df

def read_lineas(filename='lineas.csv'):
    df = pd.read_csv(filename, delimiter='|')
    return df

def read_predios(filename='predios.csv'):
    df = pd.read_csv(filename, delimiter='|')
    return df

def read_predios_eac(filename='predios_eac.csv'):
    df = pd.read_csv(filename, delimiter='|')
    return df
