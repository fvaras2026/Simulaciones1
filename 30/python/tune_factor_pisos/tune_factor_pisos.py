import optuna
import sys
import time

from bd_connection import get_connection
from simula_factor_pisos import simula_factor_pisos

_EAC = '19'
_CLASE_CONSTRUCCION = 'B'

def verifica_existe_clase_calidad(cursor, id_conjunto_predios, clase, calidad):
    args = (_EAC, id_conjunto_predios, clase, calidad)
    cursor.execute('select avaluo30.verifica_existe_clase_calidad(%s, %s, %s, %s)', args)
    return cursor.fetchone()[0]

_SQL_UPDATE_INICIO_PISOS = '''
 update av30_simulacion.iter_tune
    set inicio = current_time(3)
  where id = %s
'''

_SQL_UPDATE_FIN_PISOS = '''
 update av30_simulacion.iter_tune
    set fin = current_time(3)
  where id = %s
'''

def optimiza_pisos(cursor, id_proceso_optimizacion, id_conjunto_predios_base, num_pisos, clase, iteraciones):
    print(f'optimizando # pisos {num_pisos}, conjunto de predios base: {id_conjunto_predios_base}')

    inicio = time.time()

    args = [id_conjunto_predios_base, num_pisos, 0]
    results = cursor.callproc('avaluo30.sim_crea_conjunto_predios_num_pisos', args)
    id_conjunto_predios = results[2]
    print(f'conjunto de predios creado: {id_conjunto_predios}')

    args = [num_pisos,
            id_proceso_optimizacion,
            id_conjunto_predios,
            iteraciones,  # num iteraciones
            0,            # place holder para id creado
            ]
    results = cursor.callproc('avaluo30.crea_iter_tune', args)
    id_optimizacion = results[4]
    print(f'registro de optimizacion creado: {id_optimizacion}')

    cursor.execute(_SQL_UPDATE_INICIO_PISOS, (id_optimizacion, ))
    connection.commit()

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
    study.optimize(objective, n_trials=iteraciones)
    # study.best_params  # E.g. {'x': 2.002108042}

    cursor.execute(_SQL_UPDATE_FIN_PISOS, (id_optimizacion, ))
    connection.commit()

    fin = time.time()
    print(f'Tiempo optimización: {fin - inicio:.4f} segundos')

_SQL_NUM_PISOS = f'''
select distinct p.piso_maximo
  from av30_simulacion.cp_predio cp
  join av30_catastro.catastro c 
        on c.eac = '{_EAC}'
       and c.activo = 1 
  join av30_catastro.predio p 
        on p.id_catastro = c.id
       and p.rol = cp.rol
       and p.piso_maximo between 3 and 99
 where cp.id_conjunto_predios = %s
   and (exists (select 1
                  from av30_catastro.linea l
                 where l.id_catastro = c.id
                   and l.rol = cp.rol
                   and l.tipo_construccion = 1
                   and l.cod_clase = 'B')
		or 
        exists (select 1
                  from av30_catastro.bien_comun bc                  
                  join av30_catastro.linea l
                        on l.id_catastro = c.id
                       and l.rol = bc.rol_bien_comun
                       and l.tipo_construccion = 1
                       and l.cod_clase = 'B'
                 where bc.id_catastro = c.id
                   and bc.rol_predio = cp.rol)
		)
 order by 1
'''

_SQL_UPDATE_INICIO = '''
 update av30_simulacion.proceso_opt_factor_pisos
    set inicio = current_time(3)
  where id = %s
'''

_SQL_UPDATE_FIN = '''
 update av30_simulacion.proceso_opt_factor_pisos
    set fin = current_time(3)
  where id = %s
'''

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('uso: sys.argv[0] <id_conjunto_predios_base>')
        sys.exit(1)

    id_conjunto_predios_base = sys.argv[1]

    with get_connection() as connection:
        rows = None
        with connection.cursor() as cursor:
            # creamos proceso
            args = [id_conjunto_predios_base,
                    'maximizacion # predios en rango [0.42-0.78] (avaluo_simulacion / avaluo_muestra)',
                    0,   # placeholder p_id_proceso
            ]
            results = cursor.callproc('avaluo30.crea_proceso_opt_factor_pisos', args)
            id_proceso_optimizacion = results[2]
            print(f'proceso de optimizacion {id_proceso_optimizacion} creado')

            cursor.execute(_SQL_UPDATE_INICIO, (id_proceso_optimizacion, ))
            connection.commit()

            cursor.execute(_SQL_NUM_PISOS, (id_conjunto_predios_base, ))
            
            for row in cursor.fetchall():
                optimiza_pisos(cursor,
                               id_proceso_optimizacion,
                               id_conjunto_predios_base,
                               row[0], 
                               _CLASE_CONSTRUCCION,
                               100)  # iteraciones

            cursor.execute(_SQL_UPDATE_FIN, (id_proceso_optimizacion, ))
            connection.commit()