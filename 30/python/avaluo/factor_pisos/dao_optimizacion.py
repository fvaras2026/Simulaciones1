_SQL_SELECT_PISOS_MAXIMOS = '''
select distinct p.piso_maximo
  from av30_simulacion.cp_predio cp
  join av30_catastro.catastro c 
        on c.eac = %(eac)s
       and c.activo = 1 
  join av30_catastro.predio p 
        on p.id_catastro = c.id
       and p.rol = cp.rol
       -- and p.piso_maximo between 3 and 99
       and p.piso_maximo between 3 and 5
 where cp.id_conjunto_predios = %(id_conjunto_predios)s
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

def select_pisos_maximos(cursor, eac, id_conjunto_predios_base):
    cursor.execute(_SQL_SELECT_PISOS_MAXIMOS, 
                   {
                       'eac': eac, 
                       'id_conjunto_predios': id_conjunto_predios_base,
                   })
    return cursor.fetchall()

_SQL_INSERT_OPTIMIZACION = '''
insert into av30_factor_pisos.optimizacion (
       id_conjunto_predios,
       num_iteraciones,
       descripcion
) values (
       %(id_conjunto_predios)s,
       %(num_iteraciones)s,
       %(descripcion)s
)
'''

def insert_optimizacion(cursor, id_conjunto_predios_base, num_iteraciones, descripcion):
    cursor.execute(_SQL_INSERT_OPTIMIZACION, 
                   {
                       'id_conjunto_predios': id_conjunto_predios_base, 
                       'num_iteraciones': num_iteraciones, 
                       'descripcion': descripcion,
                   })
    return cursor.lastrowid

_SQL_INSERT_OPTIMIZACION_NUM_PISOS = '''
insert into av30_factor_pisos.optimizacion_num_pisos (
       id_optimizacion,
       id_conjunto_predios,
       num_pisos
) values (
       %(id_optimizacion)s,
       %(id_conjunto_predios)s,
       %(num_pisos)s
)
'''

def insert_optimizacion_num_pisos(cursor, id_optimizacion, id_conjunto_predios, num_pisos):
    cursor.execute(_SQL_INSERT_OPTIMIZACION_NUM_PISOS, 
                   {
                       'id_optimizacion': id_optimizacion, 
                       'id_conjunto_predios': id_conjunto_predios, 
                       'num_pisos': num_pisos,
                   })
    return cursor.lastrowid

_SQL_VERIFICA_EXISTENCIA_CLASE_CALIDAD = '''
select case when exists(
                 select 1
                   from av30_simulacion.cp_predio cp
                   join av30_catastro.catastro c 
                         on c.eac = %(eac)s
                        and c.activo = 1 
                   join av30_catastro.linea l 
                         on l.id_catastro = c.id
                        and l.rol = cp.rol
                        and l.tipo_construccion = 1
                        and l.cod_clase = %(clase)s
                        and l.calidad = %(calidad)s
                  where cp.id_conjunto_predios = %(id_conjunto_predios)s)
            then 1
            else 0
        end as existe    
'''

def verifica_existencia_clase_calidad(cursor, eac, id_conjunto_predios, clase, calidad):
    cursor.execute(_SQL_VERIFICA_EXISTENCIA_CLASE_CALIDAD, 
                   {
                       'eac': eac, 
                       'clase': clase,
                       'calidad': calidad,
                       'id_conjunto_predios': id_conjunto_predios, 
                   })
    return cursor.fetchone()[0] == 1

_SQL_INSERT_PARAM_COMPUESTO = '''
insert into av30_proceso.param_compuesto(
       nombre,
       fecha_creacion,
       eac,
       activo,
       descripcion
) values (
       %(nombre)s,
       now(),
       %(eac)s,
       1,
       %(descripcion)s
)
'''

_SQL_INSERT_FACTOR_PISOS = '''
insert into av30_param_construccion.factor_pisos(
       id_param,
       cod_clase,
       calidad,
       piso_desde,
       piso_hasta,
       factor
) values (
       %(id_param_compuesto)s,
       %(clase)s,
       %(calidad)s,
       %(num_pisos)s,
       %(num_pisos)s,
       %(factor)s
)
'''

def insert_factores_pisos(cursor, eac, num_pisos, clase, factores):
    cursor.execute(_SQL_INSERT_PARAM_COMPUESTO, 
                   {
                       'eac': eac, 
                       'nombre': 'factor_pisos',
                       'descripcion': 'factor_pisos generado de manera random por optuna',
                   })
    id_factores_pisos = cursor.lastrowid
    
    for index, factor in enumerate(factores):
        if factor > 0:
            cursor.execute(_SQL_INSERT_FACTOR_PISOS,
                           {
                              'id_param_compuesto': id_factores_pisos,
                              'clase': clase,
                              'calidad': index + 1,
                              'num_pisos': num_pisos,
                              'factor': factor,
                           })

    cursor.callproc('avaluo30.activa_param_compuesto', (id_factores_pisos, ))

    return id_factores_pisos

_SQL_GET_NUM_ITERACION = '''
select coalesce(max(iteracion), 0) + 1
  from av30_factor_pisos.optimizacion_param
 where id_optimizacion_num_pisos = %s
'''

_SQL_INSERT_OPTIMIZACION_PARAM = '''
insert into av30_factor_pisos.optimizacion_param (
       id_proceso,
       id_optimizacion_num_pisos,
       iteracion,
       factor1,
       factor2,
       factor3,
       factor4,
       factor5
) values (
       %(id_proceso)s,
       %(id_optimizacion_num_pisos)s,
       %(iteracion)s,
       %(factor1)s,
       %(factor2)s,
       %(factor3)s,
       %(factor4)s,
       %(factor5)s
)
'''

def insert_optimizacion_param(cursor, id_proceso, id_optimizacion_num_pisos, factores):
    cursor.execute(_SQL_GET_NUM_ITERACION, (id_optimizacion_num_pisos, ))
    iteracion = cursor.fetchone()[0]

    cursor.execute(_SQL_INSERT_OPTIMIZACION_PARAM, 
                   {
                       'id_proceso': id_proceso, 
                       'id_optimizacion_num_pisos': id_optimizacion_num_pisos, 
                       'iteracion': iteracion,
                       'factor1': factores[0],
                       'factor2': factores[1],
                       'factor3': factores[2],
                       'factor4': factores[3],
                       'factor5': factores[4],
                   })
