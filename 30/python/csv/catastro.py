import pandas as pd

def read_bienes_comunes(filename='bienes_comunes.csv'):
    df = pd.read_csv(filename, delimiter='|')
    return df

def read_contribuciones(filename='contribuciones.csv'):
    df = pd.read_csv(filename, delimiter='|')
    df.columns = [
        'comuna_actual',
        'manzana_actual',
        'predio_actual',
        'pre_avaluo_total',
        'pre_avaluo_exento',
        'pre_avaluo_afecto',
        'pre_avaluo_exento_ajustado',
        'rea_avaluo_total',
        'rea_avaluo_exento',
        'rea_avaluo_afecto',
        'pre_neta',
        'pre_adicional',
        'pre_sobretasa',
        'pre_sobretasa_0275',
        'pre_cuota_comparacion',
        'pre_cuota_base',
        'pre_ind_cuota_base',
        'pre_cuota',
        'pre_concepto',
        'rea1_neta',
        'rea1_adicional',
        'rea1_sobretasa',
        'rea1_sin_alza_gradual',
        'rea1_cuota',
        'rea1_concepto',
        'rea2_neta',
        'rea2_adicional',
        'rea2_sobretasa',
        'rea2_sin_alza_gradual',
        'rea2_cuota',
        'rea2_concepto',
        'destino',
        'ubicacion',
        'ano_fin',
        'simulacion',
        'sne',
        'afecto_coef_comercial',
        'dfl2',
        'vigencia_futura',
        'area_homogenea',
        'tiene_bien_comun',
        'es_padre',
        'tipo_carta',
        'eac_origen',
        'ah_origen',
        'contrib_bam',
        'cod_exencion1',
        'fin_exencion1',
        'cod_exencion2',
        'fin_exencion2',
        'rut',
        'dv',
        'comuna_cnp',
        'manzana_cnp',
        'predio_cnp'
        ]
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
