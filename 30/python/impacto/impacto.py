import pymysql
import re
import sys
from sqlalchemy import MetaData, Table, create_engine

username = "root"
password = "sdav2020"
server = "10.21.1.80"
dbname = "av30_simulacion"
db_uri = f"mysql://{username}:{password}@{server}/{dbname}"

engine = create_engine(db_uri, pool_size=20, max_overflow=0)
    
metadata_obj = MetaData()

tablas = {}
keys   = {}
result = {}

def agrega_tabla(apodo, nombre):
    tablas[apodo] = nombre

def procesa_tablas():
    with engine.connect() as connection:
        for t in tablas.items():
            stmt = Table(t[1], metadata_obj, autoload_with=engine).select()
            exstmt = connection.execute(stmt)
            keys[t[0]]   = list(exstmt.keys())
            result[t[0]] = exstmt.all()

def procesa(plantilla):
    procesa_tablas()

    with open(plantilla, encoding="utf-8") as f:
        content = f.read().splitlines()
        for s in content:
            if s.find('<EOF>') == 0:
                break

            if s[0] == '#':
                continue

            exp = re.findall(r'\{[a-z,0-9,_,\.]*\}', s)
            i0 = i1 = 0
            p = ''
            for e in exp:
                i1 = s.find(e, i0)
                p += s[i0:i1]
                if e == '{b}':
                    p += 21 * ' '
                elif e == '{b3}':
                    p += 11 * ' '
                else:
                    partes = e[1:-1].split('.')
                    if len(partes) == 2:
                        tabla = partes[0]
                        columna = partes[1]
                        icolumna = keys[tabla].index(columna)
                        r = result[tabla][0][icolumna]
                        p += str(r).replace('.', ',').rjust(21, ' ')
                i0 = i1 + len(e)
            p += s[i0:]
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
