from .iteracion_piso import procesa_iteracion_piso

def procesa_optimizacion_piso(connection, id_proceso_optimizacion, piso):
    crea_optimizacion_piso(connection, id_proceso_optimizacion, piso)

    # crea iteracion 1, factor construcción altura 1.9
    procesa_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion=1, factor_construccion_altura=1.9)

    cierra_optimizacion_piso(connection, id_proceso_optimizacion, piso)

_INSERT_OPTIMIZACION_PISO = '''
insert into av30_opt_cca.opt_piso (
    id_proceso_opt_cca,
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

_CIERRA_OPTIMIZACION_PISO = '''
update av30_opt_cca.opt_piso
   set fin = now()
 where id_proceso_opt_cca = %(id_proceso_optimizacion)s
   and piso = %(piso)s
'''

def cierra_optimizacion_piso(connection, id_proceso_optimizacion, piso):
    with connection.cursor() as cursor:
        cursor.execute(_CIERRA_OPTIMIZACION_PISO, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso
        })
        connection.commit()
