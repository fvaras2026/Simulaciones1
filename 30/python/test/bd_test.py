import mysql.connector
from bd_connection import get_connection

id_test = None

def procesa_test(connection):
    global id_test
    if not id_test:
        with connection.cursor() as cursor:
            args   = ('pruebas unitarias SNE', 0)
            result = cursor.callproc('avaluo30.procesa_test', args)
            id_test = result[1]

    return id_test

if __name__ == '__main__':
    with get_connection() as connection:
        print(procesa_test(connection))
