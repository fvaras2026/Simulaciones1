def simula_factor_pisos(cursor, id_conjunto_predios, num_pisos, clase, f1, f2, f3, f4, f5):
    # creamos factores pisos
    cursor.callproc('avaluo30.crea_factor_pisos_tune_param',
                    (num_pisos, clase, f1, f2, f3, f4, f5))

    # creamos proceso
    args = ['NAG 2026, sim 0, FS=0.6, -CC-CFF-CS-CA', # p_nombre_parametros
            0,                                        # por ahora, tasa 0 (no se esta usando)
            'catastro',
            'simulacion',
            f'iteracion num pisos = {num_pisos}',     # p_descripcion
            0,                                        # p_id_proceso
    ]
    results = cursor.callproc('avaluo30.sim_crea_proceso', args)
    id_proceso = results[5]
    print(f'proceso creado: {id_proceso}')

    # procesamos
    cursor.callproc('avaluo30.sim_procesa_conjunto_predios', [id_proceso, id_conjunto_predios])

    # guardamos info avaluo total

    # eliminamos info proceso no optimo

    return id_proceso
