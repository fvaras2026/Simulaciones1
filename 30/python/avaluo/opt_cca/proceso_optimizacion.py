from bd import bd_connection
from opt_cca.constantes import EAC
from .optimizacion_piso import procesa_optimizacion_piso
from .iteracion_piso import crea_iteracion_piso

def procesa_optimizacion(simulacion, id_conjunto_predios, descripcion, num_iteraciones):
    with bd_connection.get_connection() as connection:
        id_proceso_optimizacion = crea_proceso_optimizacion(connection, simulacion, id_conjunto_predios, descripcion, num_iteraciones)

        # por ahora optimizo piso 10
        procesa_optimizacion_piso(connection, id_proceso_optimizacion, piso=4)

        cierra_proceso_optimizacion(connection, id_proceso_optimizacion)

_SQL_INSERT_PROCESO = '''
insert into av30_opt_cca.proceso_opt_cca (
       id_simulacion,
       id_conjunto_predios,
       descripcion,
       num_iteraciones,
       inicio
)
select s.id,
       %(id_conjunto_predios)s,
       %(descripcion)s,
       %(num_iteraciones)s,
       now()
  from av30_proceso.proceso s
 where s.eac = %(eac)s
   and s.simulacion = %(simulacion)s
'''

def crea_proceso_optimizacion(connection, simulacion, id_conjunto_predios, descripcion, num_iteraciones):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_INSERT_PROCESO, {
            'eac': EAC,
            'simulacion': simulacion,
            'id_conjunto_predios': id_conjunto_predios,
            'descripcion': descripcion,
            'num_iteraciones': num_iteraciones
        })
        id_proceso_optimizacion = cursor.lastrowid
        connection.commit()
        return id_proceso_optimizacion

_SQL_CIERRA_PROCESO = '''
update av30_opt_cca.proceso_opt_cca
   set fin = now()
 where id = %(id_proceso_optimizacion)s
'''

def cierra_proceso_optimizacion(connection, id_proceso_optimizacion):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_CIERRA_PROCESO, {
            'id_proceso_optimizacion': id_proceso_optimizacion
        })
        connection.commit()
