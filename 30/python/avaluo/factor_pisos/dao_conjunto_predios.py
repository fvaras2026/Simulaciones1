_SQL_INSERT_CONJUNTO_PREDIOS = '''
insert into av30_simulacion.cp_conjunto_predios (
       id_catastro,
       descripcion
)
select cp.id_catastro,
       %s
  from av30_simulacion.cp_conjunto_predios cp
 where cp.id = %s
'''

_SQL_INSERT_PREDIOS = '''
insert into av30_simulacion.cp_predio(
       id_conjunto_predios,
       rol
)
select %s,
       p.rol
  from av30_simulacion.cp_conjunto_predios cp
  join av30_simulacion.cp_predio cpp
        on cpp.id_conjunto_predios = cp.id
  join av30_catastro.predio p 
        on p.id_catastro = cp.id_catastro
       and p.rol = cpp.rol   
       and p.piso_maximo = %s
 where cp.id = %s
'''

def insert_conjunto_predios_num_pisos(cursor, id_conjunto_predios_base, num_pisos):
    # insertamos header conjunto predios
    cursor.execute(_SQL_INSERT_CONJUNTO_PREDIOS, (f'predios {num_pisos} pisos', id_conjunto_predios_base))
    id_conjunto_predios = cursor.lastrowid

    # insertamos predios con num pisos
    cursor.execute(_SQL_INSERT_PREDIOS, (id_conjunto_predios, num_pisos, id_conjunto_predios_base))

    # completamos conjunto creado (no deberia ser necesario)
    cursor.callproc('avaluo30.completa_conjunto_predios', (id_conjunto_predios, ))

    return id_conjunto_predios
