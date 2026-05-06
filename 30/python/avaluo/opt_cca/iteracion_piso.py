from .linea import calcula_avaluo_lineas
from .predio import calcula_avaluo_predios

def procesa_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion, factor_construccion_altura):
    crea_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion, factor_construccion_altura)
    calcula_avaluo_lineas(connection, id_proceso_optimizacion, piso, iteracion)
    calcula_avaluo_predios(connection, id_proceso_optimizacion, piso, iteracion)
    cierra_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion)

_INSERT_ITERACION_PISO = '''
insert into av30_opt_cca.opt_piso_iteracion (
    id_proceso_opt_cca,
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
        cursor.execute(_INSERT_ITERACION_PISO, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion,
            'factor_construccion_altura': factor_construccion_altura,
        })
        connection.commit()

_CIERRA_ITERACION_PISO = '''
update av30_opt_cca.opt_piso_iteracion
   set fin = now()
 where id_proceso_opt_cca = %(id_proceso_optimizacion)s
   and piso = %(piso)s
   and iteracion = %(iteracion)s
'''

def cierra_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion):
    with connection.cursor() as cursor:
        cursor.execute(_CIERRA_ITERACION_PISO, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
            'iteracion': iteracion
        })
        connection.commit()
