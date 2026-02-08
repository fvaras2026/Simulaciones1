import sys
import threading
import time

from bd import bd_connection

def simula(id_proceso):
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            cursor.execute('select max(id) from avaluo30.tarea')
            id_tarea = cursor.fetchone()[0]

            t = threading.Thread(target=_print_output, args=(id_tarea, ), daemon=True)
            t.start()

            cursor.callproc('avaluo30.procesa_prueba', (id_proceso, )) 

            t.join()
            print('**** Fin prueba! ****')

def _print_output(id_tarea):
    sql = r'''select id, cod_comuna, tarea 
                from avaluo30.tarea 
               where id > %s 
                 and tarea in ('probando...', 'prueba finalizada')
               order by id'''
    with bd_connection.get_new_connection() as connection:
        connection.start_transaction(consistent_snapshot=False,
                                     isolation_level='READ COMMITTED',
                                     readonly=True)
        print('conexion temporal', id(connection))
        with connection.cursor() as cursor:
            while True:
                cursor.execute(sql, (id_tarea, ))
                row = None
                for row in cursor:
                    print(f'{row[2]} (comuna={row[1]})')
                    id_tarea = row[0]
                connection.commit()
                time.sleep(2)

                if row and row[2] == 'prueba finalizada':
                    break

if __name__ == '__main__':
    id_proceso = 413
    if len(sys.argv) > 1:
        id_proceso = int(sys.argv[1])
    simula(id_proceso)
