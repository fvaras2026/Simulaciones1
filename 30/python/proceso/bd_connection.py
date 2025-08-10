import mysql.connector

# TODO: configurar conexion!

user     = 'root'
password = 'Da1jo4NT!'
host     = 'localhost'
database = 'avaluo30'

def get_connection():
    connection = mysql.connector.connect(user=user, 
                                         password=password,
                                         host=host,
                                         database=database)
    connection.start_transaction(isolation_level='READ COMMITTED')
    return connection
