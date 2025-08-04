import optuna

from bd_connection import get_connection
from simula_factor_pisos import simula_factor_pisos

_EAC = '19'
_ID_CONJUNTO_PREDIOS_BASE = 1
_CLASE_CONSTRUCCION = 'B'

def verifica_existe_clase_calidad(cursor, id_conjunto_predios, clase, calidad):
    args = (_EAC, id_conjunto_predios, clase, calidad)
    cursor.execute('select avaluo30.verifica_existe_clase_calidad(%s, %s, %s, %s)', args)
    return cursor.fetchone()[0]

def optimiza_pisos(cursor, num_pisos, clase):
    print(f'optimizando # pisos {num_pisos}')

    args = [_ID_CONJUNTO_PREDIOS_BASE, num_pisos, 0]
    results = cursor.callproc('avaluo30.sim_crea_conjunto_predios_num_pisos', args)
    connection.commit()

    id_conjunto_predios = results[2]
    print(f'conjunto de predios creado: {id_conjunto_predios}')

    do_factores = [verifica_existe_clase_calidad(cursor, 
                                                 id_conjunto_predios, 
                                                 clase, 
                                                 calidad) for calidad in range(5)]

    def objective(trial):
        f1 = 0
        f2 = 0
        f3 = 0
        f4 = 0
        f5 = 0
        if do_factores[0]:
            f1 = trial.suggest_float('f1', 1.1, 5, step=0.1)
        if do_factores[1]:
            f2 = trial.suggest_float('f2', 1.1, 5, step=0.1)
        if do_factores[2]:
            f3 = trial.suggest_float('f3', 1.1, 5, step=0.1)
        if do_factores[3]:
            f4 = trial.suggest_float('f4', 1.1, 5, step=0.1)
        if do_factores[4]:
            f5 = trial.suggest_float('f5', 1.1, 5, step=0.1)

        id_proceso, diferencia_valor_esperado = simula_factor_pisos(id_conjunto_predios, 
                                                                    num_pisos, 
                                                                    clase, 
                                                                    f1, f2, f3, f4, f5)
        return diferencia_valor_esperado

    study = optuna.create_study()
    study.optimize(objective, n_trials=100)

    # por ahora:
    # id_proceso, diferencia_valor_esperado = simula_factor_pisos(cursor, id_conjunto_predios, num_pisos, clase, num_pisos * 1.2, 1.8, 2, 1.3, 1.5)
    # connection.commit()

# study.best_params  # E.g. {'x': 2.002108042}

_SQL_NUM_PISOS = f'''
select distinct p.piso_maximo
  from av30_simulacion.cp_predio cp
  join av30_catastro.catastro c 
        on c.eac = '{_EAC}'
       and c.activo = 1 
  join av30_catastro.predio p 
        on p.id_catastro = c.id
       and p.rol = cp.rol
       and p.piso_maximo between 7 and 99
 where cp.id_conjunto_predios = 1
 order by 1
'''

if __name__ == '__main__':
    with get_connection() as connection:
        rows = None
        with connection.cursor() as cursor:
            cursor.execute(_SQL_NUM_PISOS)
            for row in cursor.fetchall():
                optimiza_pisos(cursor, row[0], _CLASE_CONSTRUCCION)
