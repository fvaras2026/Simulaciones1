import mysql.connector

# TODO: configurar conexion!

user     = "root"
password = "sdav2020"
host     = "10.21.1.80"
database = "avaluo30"

def get_connection():
    return mysql.connector.connect(user=user, 
                                   password=password,
                                   host=host,
                                   database=database)