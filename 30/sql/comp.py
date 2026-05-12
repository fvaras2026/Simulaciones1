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
    'result',
]

for c in carpetas:
    for filename in os.listdir(c):
        if filename.endswith('.sql'):
            print(f'compilando {c}/{filename} ...')
            # subprocess.run(f'mysql -u root -p avaluo30 --password=Da1jo4NT! < {c}/{filename}', 
            # subprocess.run(f'mysql --host=10.21.1.80 --database=avaluo30 --user=root --password=sdav2020 < {c}/{filename}', 
            subprocess.run(f'mysql --host=10.30.230.37 --database=avaluo30 --user=lfyanez --password=lfyanez < {c}/{filename}', 
                           shell=True,
                           check=True)
