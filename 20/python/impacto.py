import pymysql
import re
import sys
from sqlalchemy import MetaData, Table, create_engine

username = "root"
password = ""
dbname = "avaluo20"
db_uri = f"mysql://{username}:{password}@127.0.0.1/{dbname}"

engine = create_engine(db_uri, pool_size=20, max_overflow=0)
    
metadata_obj = MetaData()

tablas = {}
result = {}

def agrega_tabla(apodo, nombre):
    tablas[apodo] = nombre

def procesa_tablas():
    with engine.connect() as connection:
        for t in tablas.items():
            stmt = Table(t[1], metadata_obj, autoload_with=engine).select()
            result[t[0]] = connection.execute(stmt).all()

def procesa(plantilla):
    procesa_tablas()

    with open(plantilla, encoding="utf-8") as f:
        lines = f.readlines()
        lines = [l.strip() for l in lines]
        for l in lines:
            if l[0] != '#':
                exp = re.findall(r'\{[a-z,0-9,_,\.]*\}', l)
                i0 = i1 = 0
                p = ''
                for e in exp:
                    i1 = l.find(e, i0)
                    p += l[i0:i1]
                    if e == '{b}':
                        p += 21 * ' '
                    elif e == '{b3}':
                        p += 11 * ' '
                    else:
                        partes = e[1:-1].split('.')
                        if len(partes) == 2:
                            tabla = partes[0]
                            columna = partes[1]
                            r = result[tabla][0][columna]
                            p += str(r).replace('.', ',').rjust(21, ' ')
                    i0 = i1 + len(e)
                p += l[i0:]
                print(p)

if __name__ == '__main__':
    # plantilla = sys.argv[1]
    # procesa(plantilla)

    tabla = Table("v_proceso_param", metadata_obj, autoload_with=engine)
    
    with engine.connect() as connection:
        stmt = tabla.select()
        rows = connection.execute(stmt).all()
        for row in rows:
            print(row)
