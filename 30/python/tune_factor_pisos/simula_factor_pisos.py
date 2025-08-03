_SQL_GET_NUM_ITERACION = '''
select coalesce(max(iteracion), 0) + 1
  from av30_simulacion.iter_tune_param
 where id_proceso = %s
   and num_pisos = %s
'''

_SQL_INSERT_ITERACION = '''
insert into av30_simulacion.iter_tune_param (
       id_proceso,
       num_pisos,
       iteracion,
       factor1,
       factor2,
       factor3,
       factor4,
       factor5
) values (%s, %s, %s, %s, %s, %s, %s, %s)
'''

_SQL_INSERT_AVALUOS = '''
insert into av30_simulacion.iter_tune_param_predio ( 
       id_proceso,
       rol,
       avaluo_muestra,
       avaluo_simulacion
)
select s.id,
       a.rol,
       m.valor,
       round(a.avaluo / 30996.73) -- UF 01/01/2022
  from av30_proceso.proceso s
  join av30_simulacion.predio_avaluo a 
        on a.id_proceso = s.id
  join av30_simulacion.muestra_usada m
        on m.rol = a.rol
 where s.id = %s
'''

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
    print(f'proceso {id_proceso} creado')

    # obtenemos num siguiente iteracion
    cursor.execute(_SQL_GET_NUM_ITERACION, (id_proceso, num_pisos))
    iteracion = cursor.fetchone()[0]

    # creamos siguiente iteracion
    cursor.execute(_SQL_INSERT_ITERACION, (id_proceso, num_pisos, iteracion, f1, f2, f3, f4, f5))

    # procesamos
    cursor.callproc('avaluo30.sim_procesa_conjunto_predios', (id_proceso, id_conjunto_predios))
    print(f'proceso {id_proceso} ejecutado')

    # guardamos info avaluo total
    cursor.execute(_SQL_INSERT_AVALUOS, (id_proceso,))
    print(f'avaluos proceso {id_proceso} consolidados')

    # eliminamos info proceso
    cursor.callproc('avaluo30.finaliza_iteracion', (id_proceso,))
    print(f'proceso {id_proceso} finalizado')

    return id_proceso
