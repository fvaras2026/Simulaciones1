import mysql.connector

# connection = None

# TODO: configurar conexion!

user     = "root"
# password = "sdav2020"
password = "Da1jo4NT!"
# host     = "10.21.1.80"
host     = "localhost"
database = "avaluo30"

def get_connection():
    return get_new_connection()
    '''
    global connection
        connection = get_new_connection()
    else:
        connection.commit()
        connection.start_transaction(isolation_level='READ COMMITTED')
    return connection
    '''

def get_new_connection():
    connection = mysql.connector.connect(user=user, 
                                         password=password,
                                         host=host,
                                         database=database)
    connection.start_transaction(isolation_level='READ COMMITTED')
    return connection

def close_connection():
    global connection
    if connection:
        connection.close()
