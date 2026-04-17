import mysql.connector

# connection = None

# TODO: configurar conexion!

user     = "root"
# user     = "lfyanez"
# password = "lfyanez"
password = "sdav2020"
# password = "Da1jo4NT!"
host     = "10.21.1.80"
# host     = "10.30.230.37"
# host     = "localhost"
database = "avaluo30"

os_user = "mysql"
os_password = "Mysql2025."
ssh_port = 22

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
