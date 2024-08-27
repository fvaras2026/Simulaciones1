from collections.abc import Mapping

_SQL_SELECT_SIMULACIONES_SAS = r'''
select simulacion
  from av30_proceso.simulacion_sas
 where eac = %s
  order by 1
'''

def get_simulaciones_sas(cursor, eac):
    cursor.execute(_SQL_SELECT_SIMULACIONES_SAS, (eac, ))
    return [row[0] for row in cursor.fetchall()]

_SQL_TRUNCATE_SIMULACIONES_SAS = '''
truncate table av30_proceso.simulacion_sas
'''

_SQL_INSERT_SIMULACION_SAS = r'''
insert into av30_proceso.simulacion_sas(eac, simulacion)
values(%(eac)s, %(simulacion)s)
'''

def set_simulaciones_sas(cursor, eac, simulaciones):
    cursor.execute(_SQL_TRUNCATE_SIMULACIONES_SAS)
    for s in simulaciones:
        cursor.execute(_SQL_INSERT_SIMULACION_SAS, {'eac': eac, 'simulacion': s})


if __name__ == '__main__':
    import bd_connection

    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            print(f"simulaciones SAS: {get_simulaciones_sas(cursor, '18')}")
            # set_simulaciones_sas(cursor, '18', [2, 3])
            # print(f"simulaciones SAS: {get_simulaciones_sas(cursor, '18')}")
            connection.commit()