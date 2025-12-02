from tabulate import tabulate

def exec_sql(cursor, sql, args=None):
    if args:
        cursor.execute(sql, args)
    else:
        cursor.execute(sql)

    column_names = [desc[0] for desc in cursor.description]
    # se obtiene el result set, y las tuplas se transforman en listas,
    # para poder modificar los datos
    rows = [list(r) for r in cursor.fetchall()]

    columnas_a_transformar = {
        'calcula_factor_frente_fondo'         : 'bool',
        'eac'                                 : 'int',
        'es_simulacion0'                      : 'bool', 
        'factor_construccion'                 : 'float',
        'factor_terreno'                      : 'float',
        'monto_exencion'                      : 'int',
        'usa_condicion_especial_construccion' : 'bool',
        'usa_datos_catastro'                  : 'bool',
        'usa_factor_altura'                   : 'bool',
        'usa_factor_comercial'                : 'bool',
        'usa_factor_guia_terreno'             : 'bool',
        'usa_valores_indicados'               : 'bool',
        'version_factor_superficie'           : 'int',
    }

    for row in rows:
        for col in columnas_a_transformar:
            if col in column_names:
                i = column_names.index(col)
                match columnas_a_transformar[col]:
                    case 'bool':
                        if row[i] == 0:
                            row[i] = False
                        elif row[i] == 1:
                            row[i] = True
                    case 'int':
                        row[i] = int(row[i])
                    case 'float':
                        row[i] = float(row[i])

    return rows, [dict(zip(column_names, r)) for r in rows]

def exec_print_sql(cursor, sql, args=None, headers=None, format=None):
    rows, dicts = exec_sql(cursor, sql, args)
    if (not headers):
        headers = [desc[0] for desc in cursor.description]

    if format:
        frows = format(rows)
    else:
        def format_value(x):
            return f"{x:.0f}" if isinstance(x, int) else str(x)
        frows = [[format_value(c) for c in row] for row in rows]

    print(tabulate(frows, headers=headers))

    return rows, dicts
