import time

from bd import bd_connection
from . import dao_optimizacion
from proceso import procesa_simulacion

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

def simula_factor_pisos(eac, id_conjunto_predios, num_pisos, id_optimizacion, clase, factores):
    inicio = time.time()

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            # creamos factores pisos
            id_factores_pisos = dao_optimizacion.insert_factores_pisos(cursor, eac, num_pisos, clase, factores)
            print(f'se ha creado el factor pisos {id_factores_pisos}, con factores {factores}')

            '''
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
            '''
            id_proceso = procesa_simulacion.procesa_simulacion(
                connection=connection,
                cursor=cursor,
                id_param_proceso=23, # por ahora...
                solo_crea_proceso=True,
            )
            print(f'proceso {id_proceso} creado')

            # por ahora...
            num_predios_avaluo_ok = 0

            '''
            # obtenemos num siguiente iteracion
            cursor.execute(_SQL_GET_NUM_ITERACION, (id_optimizacion, ))
            iteracion = cursor.fetchone()[0]

            # creamos siguiente iteracion
            cursor.execute(_SQL_INSERT_ITERACION, (id_proceso, id_optimizacion, iteracion, *factores))

            # procesamos
            cursor.callproc('avaluo30.sim_procesa_conjunto_predios', (id_proceso, id_conjunto_predios))
            print(f'proceso {id_proceso} ejecutado')

            # finalizamos procesamiento, eliminamos info proceso
            results = cursor.callproc('avaluo30.finaliza_iteracion', [id_proceso, 0])
            num_predios_avaluo_ok = results[1]
            print(f'proceso {id_proceso} finalizado, # predios con avalúo en rango = {num_predios_avaluo_cercano}')
            '''

            connection.commit()

            fin = time.time()
            print(f'Tiempo iteración: {fin - inicio:.4f} segundos')

            return id_proceso, num_predios_avaluo_ok
