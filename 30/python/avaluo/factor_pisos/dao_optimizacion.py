_EAC = '19'

_SQL_SELECT_PISOS_MAXIMOS = f'''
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

def select_pisos_maximos(cursor, id_conjunto_predios_base):
    cursor.execute(_SQL_SELECT_PISOS_MAXIMOS, (id_conjunto_predios_base, ))
    return cursor.fetchall()

_SQL_INSERT_OPTIMIZACION = '''
insert into av30_factor_pisos.optimizacion (
       id_conjunto_predios,
       num_iteraciones,
       descripcion
) values (
       %s,
       %s,
       %s
)
'''

def insert_optimizacion(cursor, id_conjunto_predios_base, num_iteraciones, descripcion):
    cursor.execute(_SQL_INSERT_OPTIMIZACION, (id_conjunto_predios_base, num_iteraciones, descripcion))
    return cursor.lastrowid

_SQL_INSERT_OPTIMIZACION_NUM_PISOS = '''
insert into av30_factor_pisos.optimizacion_num_pisos (
       id_optimizacion,
       id_conjunto_predios,
       num_pisos
) values (
       %s,
       %s,
       %s
)
'''

def insert_optimizacion_num_pisos(cursor, id_optimizacion, id_conjunto_predios, num_pisos):
    cursor.execute(_SQL_INSERT_OPTIMIZACION_NUM_PISOS, (id_optimizacion, id_conjunto_predios, num_pisos))
    return cursor.lastrowid
