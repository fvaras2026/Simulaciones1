from bd import bd_connection
from .iteracion_piso import procesa_iteracion_piso
from .print_duracion import print_duracion

def procesa_optimizacion_piso(id_proceso_optimizacion, piso):
    with bd_connection.get_connection() as connection:
        crea_optimizacion_piso(connection, id_proceso_optimizacion, piso)
        crea_conjunto_predios(connection, id_proceso_optimizacion, piso)

        # crea iteracion 1, factor construcción altura 1.9
        procesa_iteracion_piso(connection, id_proceso_optimizacion, piso, iteracion=1, factor_construccion_altura=1.9)

        cierra_optimizacion_piso(connection, id_proceso_optimizacion, piso)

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

_SQL_CREA_CONJUNTO_PREDIOS_TMP = '''
create temporary table av30_opt_cca.predios as
select pp.id_proceso,
       pp.piso,
       p.rol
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
 where pp.id_proceso = %(id_proceso_optimizacion)s
   and pp.piso = %(piso)s
'''

_SQL_CREA_CONJUNTO_PREDIOS = '''
insert into av30_opt_cca.predio(
       id_proceso, 
       piso, 
       rol,
       tipo,
       rol_padre,
       tiene_bien_comun,
       avaluo_sim_terreno,
       avaluo_muestra)
select pp.id_proceso, 
       pp.piso, 
       p.rol,
       p.tipo,
       p.rol_padre,
       p.tiene_bien_comun,
       a.avaluo_terreno,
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
  join av30_simulacion.predio_avaluo_lineas a
        on a.id_proceso = o.id_simulacion
       and a.rol = p.rol 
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
        cursor.execute('truncate table av30_opt_cca.predio')
        cursor.execute(_SQL_CREA_CONJUNTO_PREDIOS, {
            'id_proceso_optimizacion': id_proceso_optimizacion,
            'piso': piso,
        })
        connection.commit()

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
