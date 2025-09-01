import optuna
import sys
import time

from bd import bd_connection
from . import dao_conjunto_predios
from . import dao_optimizacion
from . import simula_factor_pisos

_EAC = '19'
_CLASE_CONSTRUCCION = 'B'

def verifica_existe_clase_calidad(cursor, id_conjunto_predios, clase, calidad):
    args = (_EAC, id_conjunto_predios, clase, calidad)
    cursor.execute('select avaluo30.verifica_existe_clase_calidad(%s, %s, %s, %s)', args)
    return cursor.fetchone()[0]

def optimiza_pisos(connection,
                   cursor, 
                   id_optimizacion, 
                   id_conjunto_predios_base, 
                   num_pisos, 
                   clase,
                   num_iteraciones):
    print(f'optimizando # pisos {num_pisos}, conjunto de predios base: {id_conjunto_predios_base}')

    inicio = time.time()

    id_conjunto_predios = dao_conjunto_predios.insert_conjunto_predios_num_pisos(cursor, 
                                                                                 id_conjunto_predios_base, 
                                                                                 num_pisos)
    print(f'conjunto de predios creado: {id_conjunto_predios}')

    id_optimizacion_num_pisos = dao_optimizacion.insert_optimizacion_num_pisos(cursor, 
                                                                               id_optimizacion, 
                                                                               id_conjunto_predios, 
                                                                               num_pisos)
    print(f'registro de optimizacion_num_pisos creado: {id_optimizacion_num_pisos}')

    connection.commit()

    '''
    do_factores = [verifica_existe_clase_calidad(cursor, 
                                                 id_conjunto_predios, 
                                                 clase, 
                                                 calidad + 1) for calidad in range(5)]

    def objective(trial):
        f1 = 0
        f2 = 0
        f3 = 0
        f4 = 0
        f5 = 0
        if sum(do_factores) > 0:
            if do_factores[0]:
                f1 = trial.suggest_float('f1', 1.0, 5, step=0.1)
            if do_factores[1]:
                f2 = trial.suggest_float('f2', 1.0, 5, step=0.1)
            if do_factores[2]:
                f3 = trial.suggest_float('f3', 1.0, 5, step=0.1)
            if do_factores[3]:
                f4 = trial.suggest_float('f4', 1.0, 5, step=0.1)
            if do_factores[4]:
                f5 = trial.suggest_float('f5', 1.0, 5, step=0.1)

            id_proceso, num_predios_avaluo_cercano = simula_factor_pisos(id_conjunto_predios,
                                                                         num_pisos, 
                                                                         id_optimizacion, 
                                                                         clase, 
                                                                         f1, f2, f3, f4, f5)
        return num_predios_avaluo_cercano

    study = optuna.create_study(direction='maximize')
    study.optimize(objective, n_trials=num_iteraciones)
    # study.best_params  # E.g. {'x': 2.002108042}

    fin = time.time()
    print(f'Tiempo optimización: {fin - inicio:.4f} segundos')
    '''

def procesa_optimizacion(id_conjunto_predios_base, num_iteraciones):
    desc_optimizacion = 'max(# predios con (avaluo_simulacion / avaluo_muestra) en rango [0.42-0.78[)'
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            # creamos proceso
            id_optimizacion = dao_optimizacion.insert_optimizacion(cursor, 
                                                                   id_conjunto_predios_base, 
                                                                   num_iteraciones, 
                                                                   desc_optimizacion)
            connection.commit()
            print(f'proceso de optimizacion {id_optimizacion} creado')

            for row in dao_optimizacion.select_pisos_maximos(cursor, id_conjunto_predios_base):
                optimiza_pisos(connection,
                               cursor,
                               id_optimizacion,
                               id_conjunto_predios_base,
                               row[0], 
                               _CLASE_CONSTRUCCION,
                               num_iteraciones)

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('uso: sys.argv[0] <id_conjunto_predios_base>')
        sys.exit(1)

    id_conjunto_predios_base = sys.argv[1]

    procesa_optimizacion(id_conjunto_predios_base=id_conjunto_predios_base,
                         num_iteraciones=100)
