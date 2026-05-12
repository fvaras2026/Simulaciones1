import optuna
from bd import bd_connection
from .iteracion_piso import procesa_iteracion_piso
from .print_duracion import print_duracion

def procesa_optimizacion_piso(id_proceso_optimizacion, piso):
    with bd_connection.get_connection() as connection:
        def objective(trial):
            factor_cca = trial.suggest_float('factor_cca', 1.01, 2.0, step=0.01)
            num_predios_avaluo_cercano = procesa_iteracion_piso(connection, 
                                                                id_proceso_optimizacion, 
                                                                piso, 
                                                                factor_construccion_altura=factor_cca)
            return num_predios_avaluo_cercano
    
        print(f'creando optimizacion_piso para proceso {id_proceso_optimizacion} y piso {piso}')
        crea_optimizacion_piso(connection, id_proceso_optimizacion, piso)
        print('creando conjunto de predios...')
        crea_conjunto_predios(connection, id_proceso_optimizacion, piso)
        print('creando bienes comunes...')
        crea_bienes_comunes(connection, id_proceso_optimizacion, piso)

        print('iniciando optimización...')
        study = optuna.create_study(direction='maximize')
        study.optimize(objective, n_trials=get_num_iteraciones(connection, id_proceso_optimizacion))

        cierra_optimizacion_piso(connection, id_proceso_optimizacion, piso)
        print(f'optimización piso {piso} finalizada. Mejor resultado: {study.best_value} predios con avaluo cercano, factor cca: {study.best_params["factor_cca"]}')

_INSERT_OPTIMIZACION_PISO = '''
insert into av30_opt_cca.proceso_piso (
    id_proceso,
    piso,
    inicio
) values (
    %(id_proceso_optimizacion)s,
    %(piso)s, 
    now()
)
'''

def crea_optimizacion_piso(connection, id_proceso_optimizacion, piso):
    with connection.cursor() as cursor:
        cursor.execute(_INSERT_OPTIMIZACION_PISO, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso
        })
        connection.commit()

_SQL_CREA_CONJUNTO_PREDIOS = '''
insert into av30_opt_cca.predio(
       id_proceso, 
       piso, 
       rol,
       tipo,
       rol_padre,
       tiene_bien_comun,
       avaluo_sim_terreno,
       avaluo_sim_lineas_terreno,
       avaluo_sim_partes_terreno,
       avaluo_sim_global,
       factor_sim_avaluo_global,
       avaluo_muestra)
select pp.id_proceso, 
       pp.piso, 
       p.rol,
       p.tipo,
       p.rol_padre,
       p.tiene_bien_comun,
       al.avaluo_terreno,
       a.avaluo_lineas_terreno,
       a.avaluo_partes_terreno,
       a.avaluo_global,
       a.factor_avaluo_global,
       round(m.valor * uf.valor) as avaluo_muestra
  from av30_opt_cca.proceso_piso pp
  join av30_opt_cca.proceso o
        on o.id = pp.id_proceso
  join av30_simulacion.cp_conjunto_predios ccp
        on ccp.id = o.id_conjunto_predios
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = ccp.id
  join av30_catastro.predio p
        on p.id_catastro = ccp.id_catastro
       and p.rol = cp.rol
       and p._piso_maximo_calculado = pp.piso
  join av30_simulacion.predio_avaluo a
        on a.id_proceso = o.id_simulacion
       and a.rol = p.rol 
  join av30_simulacion.predio_avaluo_lineas al
        on al.id_proceso = o.id_simulacion
       and al.rol = p.rol 
  left join av30_muestras.muestra m
        on m.rol = p.rol
  left join av30_general.uf uf
        on uf.semestre = 20261
 where pp.id_proceso = %(id_proceso_optimizacion)s
   and pp.piso = %(piso)s
'''

@print_duracion
def crea_conjunto_predios(connection, id_proceso_optimizacion, piso):
    with connection.cursor() as cursor:
        print('truncando tabla av30_opt_cca.predio...')
        cursor.execute('truncate table av30_opt_cca.predio')
        print('insertando en tabla av30_opt_cca.predio...')
        cursor.execute(_SQL_CREA_CONJUNTO_PREDIOS, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
        })
        connection.commit()
        print(f'conjunto de predios creado para proceso {id_proceso_optimizacion} y piso {piso}')

_SQL_CREA_BIENES_COMUNES = '''
insert into av30_opt_cca.bien_comun (
       id_proceso,
       piso,
       rol_predio,
       rol_bien_comun,
       num_bien_comun,
       factor_prorrateo
)
select pp.id_proceso,
       pp.piso,
       bc.rol_predio,
       bc.rol_bien_comun,
       bc.num_bien_comun,
       bc.factor_prorrateo
  from av30_opt_cca.proceso_piso pp
  join av30_opt_cca.proceso o
        on o.id = pp.id_proceso
  join av30_proceso.proceso s 
        on s.id = o.id_simulacion
  join av30_opt_cca.predio p
        on p.id_proceso = pp.id_proceso
       and p.piso = pp.piso
       and p.tiene_bien_comun = 1
  join av30_catastro.bien_comun bc
        on bc.id_catastro = s.id_catastro
       and bc.rol_predio = p.rol 
 where pp.id_proceso = %(id_proceso_optimizacion)s
   and pp.piso = %(piso)s
'''

@print_duracion
def crea_bienes_comunes(connection, id_proceso_optimizacion, piso):
    with connection.cursor() as cursor:
        print('truncando tabla av30_opt_cca.bien_comun...')
        cursor.execute('truncate table av30_opt_cca.bien_comun')
        print('insertando en tabla av30_opt_cca.bien_comun...')
        cursor.execute(_SQL_CREA_BIENES_COMUNES, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
        })
        connection.commit()
        print(f'bienes comunes creados para proceso {id_proceso_optimizacion} y piso {piso}')

_CIERRA_OPTIMIZACION_PISO = '''
update av30_opt_cca.proceso_piso
   set fin = now()
 where id_proceso = %(id_proceso_optimizacion)s
   and piso = %(piso)s
'''

def cierra_optimizacion_piso(connection, id_proceso_optimizacion, piso):
    with connection.cursor() as cursor:
        cursor.execute(_CIERRA_OPTIMIZACION_PISO, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso
        })
        connection.commit()

_SQL_GET_NUM_ITERACIONES = '''
select num_iteraciones
  from av30_opt_cca.proceso
 where id = %(id_proceso_optimizacion)s
'''

def get_num_iteraciones(connection, id_proceso_optimizacion):
      with connection.cursor() as cursor:
            cursor.execute(_SQL_GET_NUM_ITERACIONES, {
                  'id_proceso_optimizacion': id_proceso_optimizacion
            })
            return cursor.fetchone()[0]
