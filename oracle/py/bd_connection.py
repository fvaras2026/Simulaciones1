def get_oracle_connection():
    import oracledb
    cs = '(description= (retry_count=20)(retry_delay=3)(address=(protocol=tcps)(port=1522)(host=adb.eu-paris-1.oraclecloud.com))(connect_data=(service_name=ge3b013597b4cfd_jcninstance01_tp.adb.oraclecloud.com))(security=(ssl_server_dn_match=yes)))'
    pwd = 'Da1jo4PS!!!!'
    return oracledb.connect(user='admin',
                            password=pwd,
                            dsn=cs,
                            wallet_location='/Users/Shared/oraclecloud/instance01',
                            wallet_password=pwd)

def get_postgres_connection():
    import psycopg2
    return psycopg2.connect("dbname='pruebas' user='postgres' host='localhost' password=''")
