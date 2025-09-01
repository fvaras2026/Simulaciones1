import time

from bd import bd_connection

_SQL_GET_NUM_ITERACION = '''
select coalesce(max(iteracion), 0) + 1
  from av30_simulacion.iter_tune_param
 where id_iter_tune = %s
'''

_SQL_INSERT_ITERACION = '''
insert into av30_simulacion.iter_tune_param (
       id_proceso,
       id_iter_tune,
       iteracion,
       factor1,
       factor2,
       factor3,
       factor4,
       factor5
) values (%s, %s, %s, %s, %s, %s, %s, %s)
'''

def simula_factor_pisos(id_conjunto_predios, num_pisos, id_optimizacion, clase, f1, f2, f3, f4, f5):
    inicio = time.time()

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            # creamos factores pisos
            cursor.callproc('avaluo30.crea_factor_pisos_tune_param',
                            (num_pisos, clase, f1, f2, f3, f4, f5))

            # creamos proceso
            args = ['NAG 2026, sim 0, FS=0.6, -CC-CFF-CS-CA',       # p_nombre_parametros
                    0,                                              # por ahora, tasa 0 (no se esta usando)
                    'catastro',
                    'simulacion',
                    f'iteracion id_iter_tune = {id_optimizacion}',  # p_descripcion
                    0,                                              # p_id_proceso
            ]
            results = cursor.callproc('avaluo30.sim_crea_proceso', args)
            id_proceso = results[5]
            print(f'proceso {id_proceso} creado')

            # obtenemos num siguiente iteracion
            cursor.execute(_SQL_GET_NUM_ITERACION, (id_optimizacion, ))
            iteracion = cursor.fetchone()[0]

            # creamos siguiente iteracion
            cursor.execute(_SQL_INSERT_ITERACION, (id_proceso, id_optimizacion, iteracion, f1, f2, f3, f4, f5))

            # procesamos
            cursor.callproc('avaluo30.sim_procesa_conjunto_predios', (id_proceso, id_conjunto_predios))
            print(f'proceso {id_proceso} ejecutado')

            # finalizamos procesamiento, eliminamos info proceso
            results = cursor.callproc('avaluo30.finaliza_iteracion', [id_proceso, 0])
            num_predios_avaluo_cercano = results[1]
            print(f'proceso {id_proceso} finalizado, # predios con avalúo en rango = {num_predios_avaluo_cercano}')

            connection.commit()

            fin = time.time()
            print(f'Tiempo iteración: {fin - inicio:.4f} segundos')

            return id_proceso, num_predios_avaluo_cercano
