_SQL_ID_PARAM_VIGENTE = r'''
select max(id)
  from av30_proceso.param_compuesto
 where nombre = %s
   and eac = %s
   and activo = 1
'''

def get_id_param_vigente(cursor, eac, nombre_param):
    cursor.execute(_SQL_ID_PARAM_VIGENTE, (nombre_param, eac))
    return cursor.fetchone()[0]

_SQL_INSERT_CABECERA_PARAM = r'''
insert into av30_proceso.param_compuesto(
       nombre, 
       fecha_creacion,
       eac,
       activo,
       tipo_moneda_montos,
       moneda_montos,
       descripcion) 
values (
       %s, 
       sysdate(),
       %s,
       1,
       %s,
       %s,
       %s
       )
'''

def insert_cabecera_param(cursor, eac, nombre_param, moneda_montos):
    # inserta cabecera de datos (av30_proceso.param_compuesto)
    param = (nombre_param, 
             eac, 
             '$' if moneda_montos else None, 
             moneda_montos, 
             nombre_param)
    cursor.execute(_SQL_INSERT_CABECERA_PARAM, param)
    return cursor.lastrowid

_SQL_DESACTIVA_PARAM_VIGENTE = r'''
update av30_proceso.param_compuesto
   set activo = 0
 where nombre = %s
   and eac = %s
   and id = %s
   and activo = 1
'''

def desactiva_param_vigente(cursor, eac, nombre_param, id_param_vigente):
    param = (nombre_param, 
             eac, 
             id_param_vigente)
    cursor.execute(_SQL_DESACTIVA_PARAM_VIGENTE, param)

if __name__ == '__main__':
    import bd_connection

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            print(f"param vigente valor_terreno: {get_id_param_vigente(cursor, '18', 'valor_terreno')}")