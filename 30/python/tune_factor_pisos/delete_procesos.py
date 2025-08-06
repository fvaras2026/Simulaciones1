import sys

from bd_connection import get_connection

_SQL_DELETE_PROCESOS = '''
delete from av30_proceso.proceso
 where id between %s and %s
'''

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('uso: sys.argv[0] <id proceso inicial> [<id proceso final>]')
        sys.exit(1)

    id_proceso_inicial = int(sys.argv[1])
    id_proceso_final = id_proceso_inicial
    if len(sys.argv) > 2:
        id_proceso_final = int(sys.argv[2])

    with get_connection() as connection:
        with connection.cursor() as cursor:
            for id_proceso in range(id_proceso_inicial, id_proceso_final+1):
                print(f'eliminando proceso {id_proceso}...')
                cursor.callproc('avaluo30.delete_proceso_todo', (id_proceso, ))
                connection.commit()

            cursor.execute(_SQL_DELETE_PROCESOS, (id_proceso_inicial, id_proceso_final))
            connection.commit()
