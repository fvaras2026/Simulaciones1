import time

from bd import bd_connection
from . import dao_iteracion
from . import dao_optimizacion
from proceso import procesa_simulacion

def simula_factor_pisos(eac, 
                        id_conjunto_predios, 
                        num_pisos, 
                        id_optimizacion, 
                        id_optimizacion_num_pisos, 
                        clase, 
                        factores):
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
                id_conjunto_predios=id_conjunto_predios,
                solo_crea_proceso=True,
                factor_terreno=0.6,
                factor_construccion=0.6,
                es_simulacion0=0,
                usa_datos_catastro=0,
                calcula_factor_frente_fondo=0,
                usa_condicion_especial_construccion=1,
                usa_factor_altura=0,
                usa_factor_comercial=0,
                usa_factor_guia_terreno=1,
                # descripcion_proceso=f'{id_optimizacion}/{num_pisos}, f={factores}'
                # por ahora id, hay que redondear los factores
                descripcion_proceso=f'optimizacion {id_optimizacion}/{num_pisos}, f={id_factores_pisos}'
            )
            print(f'proceso {id_proceso} creado')

            # por ahora...
            num_predios_avaluo_ok = 0

            dao_optimizacion.insert_optimizacion_param(
                            cursor, 
                            id_proceso, 
                            id_optimizacion_num_pisos, 
                            factores)

            # procesamos
            cursor.callproc('avaluo30.simula', (id_proceso, ))
            connection.commit()
            print(f'proceso {id_proceso} ejecutado')

            '''
            # finalizamos procesamiento, eliminamos info proceso
            results = cursor.callproc('avaluo30.finaliza_iteracion', [id_proceso, 0])
            num_predios_avaluo_ok = results[1]
            print(f'proceso {id_proceso} finalizado, # predios con avalúo en rango = {num_predios_avaluo_cercano}')
            '''

            num_predios_ok = dao_iteracion.finaliza_iteracion(cursor, id_proceso)
            print(f'proceso {id_proceso} finalizado, # predios con avalúo en rango = {num_predios_ok}')

            connection.commit()

            fin = time.time()
            print(f'Tiempo iteración: {fin - inicio:.4f} segundos')

            return id_proceso, num_predios_avaluo_ok
