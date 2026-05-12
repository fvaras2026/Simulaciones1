from bd import bd_connection
from opt_cca.constantes import EAC
from .optimizacion_piso import procesa_optimizacion_piso

def procesa_optimizacion(simulacion, id_conjunto_predios, descripcion, num_iteraciones):
    with bd_connection.get_connection() as connection:
        id_proceso_optimizacion = crea_proceso_optimizacion(connection, simulacion, id_conjunto_predios, descripcion, num_iteraciones)

        # pisos = get_pisos_optimizacion(connection, id_conjunto_predios)
        # for piso in pisos:
            # procesa_optimizacion_piso(id_proceso_optimizacion, piso)
        procesa_optimizacion_piso(id_proceso_optimizacion, piso=5)

        cierra_proceso_optimizacion(connection, id_proceso_optimizacion)

_SQL_INSERT_PROCESO = '''
insert into av30_opt_cca.proceso (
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
update av30_opt_cca.proceso
   set fin = now()
 where id = %(id_proceso_optimizacion)s
'''

def cierra_proceso_optimizacion(connection, id_proceso_optimizacion):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_CIERRA_PROCESO, {
            'id_proceso_optimizacion': id_proceso_optimizacion
        })
        connection.commit()

_SQL_GET_PISOS = '''
select distinct
       p._piso_maximo_calculado 
  from av30_simulacion.cp_conjunto_predios ccp
  join av30_simulacion.cp_predio cp
        on cp.id_conjunto_predios = ccp.id
  join av30_catastro.predio p
        on p.id_catastro = ccp.id_catastro 
       and p.rol = cp.rol
 where ccp.id = %(id_conjunto_predios)s
 order by 1
'''

def get_pisos_optimizacion(connection, id_conjunto_predios):
    with connection.cursor() as cursor:
        cursor.execute(_SQL_GET_PISOS, {
            'id_conjunto_predios': id_conjunto_predios
        })
        return [row[0] for row in cursor.fetchall()]