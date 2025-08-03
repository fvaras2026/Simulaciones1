#!/usr/bin/env python3

import os
import subprocess

carpetas = [
    'avaluo',
    'avaluo_exento',
    'cartas',
    'catastro',
    'catastro_ext',
    'general',
    'giro',
    'lineas_construccion',
    'lineas_suelo',
    'lineas_terreno',
    'param_construccion',
    'param_proceso',
    'param_suelo',
    'predios',
    'proceso',
    'reavaluo',
    'simulacion_ext',
    'test',
    'tune_param',
    'verificacion',
]

for c in carpetas:
    for filename in os.listdir(c):
        if filename.endswith('.sql'):
            print(f'compilando {c}/{filename} ...')
            subprocess.run(f'sudo mysql -u root -p avaluo30 --password=Da1jo4NT! < {c}/{filename}', 
                           shell=True,
                           check=True)
