from .linea import procesa_lineas
from .predio import procesa_predios
from bd import bd_connection

def procesa_iteracion_piso(connection, id_proceso_optimizacion, piso, factor_construccion_altura):
# def procesa_iteracion_piso(id_proceso_optimizacion, piso, factor_construccion_altura):
    # with bd_connection.get_connection() as connection:
        iteracion = get_siguiente_iteracion(connection, id_proceso_optimizacion, piso)
        crea_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion, factor_construccion_altura)
        procesa_lineas(connection, id_proceso_optimizacion, piso, iteracion)
        procesa_predios(connection, id_proceso_optimizacion, piso, iteracion)
        cierra_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion)
        return get_num_predios_avaluo_cercano(connection, id_proceso_optimizacion, piso, iteracion)

_SQL_GET_SIGUIENTE_ITERACION = '''
select coalesce(max(iteracion), 0) + 1 as siguiente_iteracion
  from av30_opt_cca.proceso_piso_iteracion
 where id_proceso = %(id_proceso_optimizacion)s
   and piso = %(piso)s
'''

def get_siguiente_iteracion(connection, id_proceso_optimizacion, piso):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_GET_SIGUIENTE_ITERACION, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso
        })
        return cursor.fetchone()[0]

_SQL_INSERT_ITERACION_PISO = '''
insert into av30_opt_cca.proceso_piso_iteracion (
    id_proceso,
    piso,
    iteracion,
    factor_construccion_altura,
    inicio
) values (
    %(id_proceso_optimizacion)s,
    %(piso)s,
    %(iteracion)s,
    %(factor_construccion_altura)s,
    now()
)
'''

def crea_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion, factor_construccion_altura):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_INSERT_ITERACION_PISO, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
            'factor_construccion_altura': factor_construccion_altura,
        })
        connection.commit()

_SQL_CIERRA_ITERACION_PISO = '''
update av30_opt_cca.proceso_piso_iteracion
   set fin = now()
 where id_proceso = %(id_proceso_optimizacion)s
   and piso = %(piso)s
   and iteracion = %(iteracion)s
'''

def cierra_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_CIERRA_ITERACION_PISO, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion
        })
        connection.commit()

_SQL_SELECT_COUNT_PREDIOS_OK = '''
select count(*)
  from av30_opt_cca.predio_avaluo a
 where a.id_proceso = %(id_proceso_optimizacion)s
   and a.piso = %(piso)s
   and a.iteracion = %(iteracion)s
   and a.avaluo_muestra > 0
   and a.avaluo / a.avaluo_muestra between 0.42 and 0.78
'''

def get_num_predios_avaluo_cercano(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_SELECT_COUNT_PREDIOS_OK, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion
        })
        return cursor.fetchone()[0]
