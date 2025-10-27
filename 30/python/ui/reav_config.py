# _dir_local_base='V:'
_dir_local_base='/Users/juancla'
# _dir_servidor_base='E:/Reavaluo_SNE_2023'
_dir_servidor_base='/Users/Shared'

# valor inicial (UI permite seleccionar el reavaluo)
eac = '19' # reavaluo 2026

# directorio donde copiar archivos, en el servidor donde reside MySQL
dir_servidor=None # 'V:/REAV_SNE_2025'

# directorio donde generar archivos de la simulacion (maecontot, etc.)
dir_export_sim=None # 'V:/REAV_SNE_2025/sim'

# directorio donde generar archivos para SAS
dir_export_sas=None # 'V:/REAV_SNE_2025/sas'

# directorio donde generar archivos para la Subdireccion de Tecnologia
dir_export_sdti=None # 'V:/REAV_SNE_2025/sdti'

# directorio con vista desde servidor (BD) (traducir para BD)
dir_servidor_vista_servidor=None # 'E:/Reavaluo_SNE_2023/REAV_SNE_2025'

# por ahora config, en el futuro debe ingresarse
moneda_valores_terreno=None # 20221

geometry='1600x900'

reavaluos = [
    {'reavaluo': '2024 agrícola',    'eac': '16', 'dir': 'REAV_AGRICOLA_2024', 'moneda_terreno': 20241},
    {'reavaluo': '2024 SNE',         'eac': '17', 'dir': 'RAV_SNE_2024',       'moneda_terreno': 20221},
    {'reavaluo': '2025 SNE',         'eac': '18', 'dir': 'REAV_SNE_2025',      'moneda_terreno': 20221},
    # {'reavaluo': '2026 no agrícola', 'eac': '19', 'dir': 'REAV_2026',          'moneda_terreno': 20251}, # 20261 cuando se tenga
    {'reavaluo': '2026 no agrícola', 'eac': '19', 'dir': '',          'moneda_terreno': 20252}, # 20261 cuando se tenga
]

def set_data(root=None):
    global dir_servidor, dir_export_sim, dir_export_sas, dir_export_sdti
    global dir_servidor_vista_servidor
    global moneda_valores_terreno
    reavaluo = [r for r in reavaluos if r['eac'] == eac]
    if reavaluo:
        reavaluo = reavaluo[0]
        if root:
            root.title('Simulación reavalúo ' + reavaluo['reavaluo'])
        dir_servidor = f'{_dir_local_base}/{reavaluo['dir']}'
        dir_export_sim = f'{dir_servidor}/sim'
        # dir_export_sas = f'{dir_servidor}/sas'
        dir_export_sas = dir_servidor
        dir_export_sdti = f'{dir_servidor}/sdti'
        dir_servidor_vista_servidor = f'{_dir_servidor_base}/{reavaluo['dir']}'
        moneda_valores_terreno = reavaluo['moneda_terreno']

        '''
        print('eac:', eac)
        print('dir_servidor:', dir_servidor)
        print('dir_export_sim:', dir_export_sim)
        print('dir_export_sas:', dir_export_sas)
        print('dir_export_sdti:', dir_export_sdti)
        print('dir_servidor_vista_servidor:', dir_servidor_vista_servidor)
        print('moneda_valores_terreno:', moneda_valores_terreno)
        '''

def set_reavaluo(reavaluo, root=None):
    global eac
    dict = [r for r in reavaluos if r['reavaluo'] == reavaluo]
    if dict:
        eac = dict[0]['eac']
    set_data(root)

def get_indice_reavaluo_actual():
    return next((i for i, r in enumerate(reavaluos) if r['eac'] == eac), -1)
