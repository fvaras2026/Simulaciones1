import mysql.connector

connection = None

# TODO: configurar conexion!

user     = "root"
password = "sdav2020"
host     = "10.21.1.80"
database = "avaluo30"

def get_connection():
    global connection
    if connection is None:
        connection = get_new_connection()
    return connection

def get_new_connection():
    return mysql.connector.connect(user=user, 
                                   password=password,
                                   host=host,
                                   database=database)

def close_connection():
    global connection
    if connection:
        connection.close()
