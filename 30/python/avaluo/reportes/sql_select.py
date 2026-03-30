def crea_select_headers(columnas_sql, labels):
    headers = []
    for columna in columnas_sql:
        if columna[1] in ['main'] + (labels if labels is not None else []):
            headers.append(columna[0])

    return headers

def crea_select(columnas_sql, labels, from_sql):
    sql_select = 'select'
    delim = ''
    for columna in columnas_sql:
        if columna[1] in ['main'] + (labels if labels is not None else []):
            sql_select += f'{delim} {columna[2]}'
            delim = ','

    return sql_select + from_sql

def agrega_condicion(sql_select, condicion):
    if 'where' in sql_select:
        sql_select += f' and {condicion}'
    else:
        sql_select += f' where {condicion}'

    return sql_select

def cierra_select(sql_select, fin):
    sql_select += f' {fin}'
    return sql_select

if __name__ == '__main__':
    from . import sql_procesos
    labels = ['detalle']
    print(crea_select_headers(sql_procesos.COLUMNAS_PROCESOS, labels))
    sql = crea_select(sql_procesos.COLUMNAS_PROCESOS, labels, sql_procesos.FROM_PROCESOS)
    sql = agrega_condicion(sql, 's.simulacion in (1, 3, 20)')
    sql = cierra_select(sql, sql_procesos.FIN_PROCESOS)
    print(sql)