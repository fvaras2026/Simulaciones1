from collections.abc import Mapping

_SQL_ID_PARAM_VIGENTE = r'''
select max(id)
  from av30_proceso.param_compuesto
 where nombre = %s
   and eac = %s
   and activo = 1
'''

def get_id_param_vigente(cursor, eac, nombre_param):
    cursor.execute(_SQL_ID_PARAM_VIGENTE, (nombre_param, eac))
    return cursor.fetchone()[0]

_SQL_INSERT_CABECERA_PARAM = r'''
insert into av30_proceso.param_compuesto(
       nombre, 
       fecha_creacion,
       eac,
       activo,
       tipo_moneda_montos,
       moneda_montos,
       descripcion) 
values (
       %s, 
       sysdate(),
       %s,
       1,
       %s,
       %s,
       %s
       )
'''

def insert_cabecera_param(cursor, eac, nombre_param, moneda_montos):
    # inserta cabecera de datos (av30_proceso.param_compuesto)
    param = (nombre_param, 
             eac, 
             '$' if moneda_montos else None, 
             moneda_montos, 
             nombre_param)
    cursor.execute(_SQL_INSERT_CABECERA_PARAM, param)
    return cursor.lastrowid

_SQL_DESACTIVA_PARAM_VIGENTE = r'''
update av30_proceso.param_compuesto
   set activo = 0
 where nombre = %s
   and eac = %s
   and id = %s
   and activo = 1
'''

def desactiva_param_vigente(cursor, eac, nombre_param, id_param_vigente):
    param = (nombre_param, 
             eac, 
             id_param_vigente)
    cursor.execute(_SQL_DESACTIVA_PARAM_VIGENTE, param)

_SQL_GET_INFO_PARAM = r'''
select p.id, p.fecha_creacion, p.descripcion, count(*)
  from av30_proceso.param_compuesto p
  join {tabla_param} v on v.id_param = coalesce(p.id_ref, p.id)
 where p.id = %s
 group by 1, 2, 3
'''

def get_info_param(cursor, tabla_param, id_param):
    cursor.execute(_SQL_GET_INFO_PARAM.format(tabla_param=tabla_param), (id_param, ))
    row = list(cursor.fetchone())
    columnas = ['id', 'fecha_creacion', 'descripcion', 'num_registros']
    return {t[0]: t[1] for t in zip(columnas, row)}

_SQL_GET_COUNT = r'''
select count(*)
  from av30_proceso.param_compuesto p
  join {tabla_param} v
        on v.id_param = coalesce(p.id_ref, p.id)
 where p.id = %s
'''

_SQL_GET_DIFERENCIA_COUNT = r'''
select count(*)
  from av30_proceso.param_compuesto p1
  join av30_proceso.param_compuesto p2
        on p2.id = %(id_param_2)s 
  join {tabla_param} v1
        on v1.id_param = coalesce(p1.id_ref, p1.id)
  left join {tabla_param} v2 
        on v2.id_param = coalesce(p2.id_ref, p2.id)
       and {condicion_llaves_iguales}
 where p1.id = %(id_param_1)s
   and v2.id_param is null
'''

_SQL_GET_IGUALES_TODOS_COUNT = r'''
select sum(case when {condicion_valores_iguales} then 1 else 0 end) as iguales,
       count(*) as todos
  from av30_proceso.param_compuesto p1
  join av30_proceso.param_compuesto p2
        on p2.id = %s 
  join {tabla_param} v1
        on v1.id_param = coalesce(p1.id_ref, p1.id)
  left join {tabla_param} v2 
        on v2.id_param = coalesce(p2.id_ref, p2.id)
       and {condicion_llaves_iguales}
 where p1.id = %s
'''

_SQL_GET_REGISTROS_MODIFICADOS = r'''
select {llaves}, {valores}
  from av30_proceso.param_compuesto p1
  join av30_proceso.param_compuesto p2
        on p2.id = %(id_param_nuevo)s
  join {tabla_param} v1
        on v1.id_param = coalesce(p1.id_ref, p1.id)
  join {tabla_param} v2 
        on v2.id_param = coalesce(p2.id_ref, p2.id)
       and {condicion_llaves_iguales}
       and {condicion_valores_distintos}
 where p1.id = %(id_param_viejo)s
 order by {llaves}
 limit 500
'''

_SQL_GET_REGISTROS_DIFERENCIA = r'''
select {llaves}, {valores}
  from av30_proceso.param_compuesto p1
  join av30_proceso.param_compuesto p2
        on p2.id = %(id_param_2)s
  join {tabla_param} v1
        on v1.id_param = coalesce(p1.id_ref, p1.id)
  left join {tabla_param} v2 
        on v2.id_param = coalesce(p2.id_ref, p2.id)
       and {condicion_llaves_iguales}
 where p1.id = %(id_param_1)s
   and v2.id_param is null
 order by {llaves}
 limit 500
'''

class DaoComparaParam:
    def __init__(self, tabla_param, llave, valores=None):
        self.tabla_param = tabla_param
        self.llave = llave
        self.valores = valores if valores else llave

    def get_count(self, cursor, id_param):
        sql = _SQL_GET_COUNT
        sql = sql.format(tabla_param=self.tabla_param)
        print('**** count')
        print(sql)
        cursor.execute(sql, (id_param, ))
        row = cursor.fetchone()
        return (row[0])

    def get_diferencia_count(self, cursor, id_param_1, id_param_2):
        sql = _SQL_GET_DIFERENCIA_COUNT
        sql = sql.format(tabla_param=self.tabla_param,
                         condicion_llaves_iguales=self.get_condicion_llaves_iguales('v1', 'v2'))
        cursor.execute(sql, {'id_param_1': id_param_1, 'id_param_2': id_param_2})
        return cursor.fetchone()[0]

    def get_iguales_todos_count(self, cursor, id_param_1, id_param_2):
        sql = _SQL_GET_IGUALES_TODOS_COUNT
        sql = sql.format(tabla_param=self.tabla_param,
                         condicion_llaves_iguales=self.get_condicion_llaves_iguales('v1', 'v2'),
                         condicion_valores_iguales=self.get_condicion_valores_iguales('v1', 'v2'),
        )
        print('**** count')
        print(sql)
        cursor.execute(sql, (id_param_1, id_param_2))
        row = cursor.fetchone()
        return (row[0], row[1])

    def get_registros_modificados(self, cursor, id_param_viejo, id_param_nuevo):
        sql = _SQL_GET_REGISTROS_MODIFICADOS
        sql = sql.format(tabla_param=self.tabla_param,
                         llaves=self.get_llaves('v1'),
                         valores=self.get_valores2('v1', 'v2'),
                         condicion_llaves_iguales=self.get_condicion_llaves_iguales('v1', 'v2'),
                         condicion_valores_distintos=self.get_condicion_valores_distintos('v1', 'v2'),
        )
        # print('**** modificados')
        # print(sql)
        cursor.execute(sql, 
                       {'id_param_viejo': id_param_viejo, 
                        'id_param_nuevo': id_param_nuevo})
        return [row for row in cursor]

    def get_registros_diferencia(self, cursor, id_param_1, id_param_2):
        sql = _SQL_GET_REGISTROS_DIFERENCIA
        sql = sql.format(tabla_param=self.tabla_param,
                         llaves=self.get_llaves('v1'),
                         valores=self.get_valores('v1'),
                         condicion_llaves_iguales=self.get_condicion_llaves_iguales('v1', 'v2')
        )
        cursor.execute(sql, 
                       {'id_param_1': id_param_1, 
                        'id_param_2': id_param_2})
        return [row for row in cursor]

    def get_condicion_llaves_iguales(self, tabla1, tabla2):
        return self.get_condicion_columnas(tabla1, tabla2, self.llave, '=')

    def get_condicion_valores_iguales(self, tabla1, tabla2):
        if not self.valores:
            return self.get_condicion_llaves_iguales(tabla1, tabla2)
        return self.get_condicion_columnas(tabla1, tabla2, self.valores, '<=>')

    # cambiar esto: valores distintos = count - iguales
    def get_condicion_valores_distintos(self, tabla1, tabla2):
        return self.get_condicion_columnas(tabla1, tabla2, self.valores, '<>', conector_logico='or')

    def get_condicion_columnas(self, tabla1, tabla2, columnas, comparador, conector_logico='and'):
        condicion = ''
        conector = ''
        for col in columnas:
            c1 = f'{tabla1}.{col}'
            c2 = f'{tabla2}.{col}'
            if isinstance(columnas, Mapping):
                valor_default = columnas[col]
                if valor_default:
                    c1 = f'coalesce({c1}, {valor_default})'
                    c2 = f'coalesce({c2}, {valor_default})'
            condicion += f'{conector}{c1} {comparador} {c2}'
            conector = ' ' + conector_logico + ' '

        return '(' + condicion + ')'

    def get_llaves(self, alias):
        return self.get_columnas(alias, self.llave)

    def get_valores(self, alias):
        return self.get_columnas(alias, self.valores)

    def get_columnas(self, alias, columnas):
        s = ''
        delim = ''
        for v in columnas:
            s += f'{delim} {alias}.{v}'
            delim = ','
        return s

    def get_valores2(self, alias1, alias2):
        s = ''
        delim = ''
        for v in self.valores:
            s += f'{delim} {alias1}.{v}'
            delim = ','
            s += f'{delim} {alias2}.{v}'
        return s


if __name__ == '__main__':
    import bd_connection
    dao = DaoComparaParam('av30_param_terreno.datos_terreno_predio', 
                          ['rol'], 
                          ['cod_ah', 'cod_excepcion', 'factor_excepcion', 'factor_guia_terreno'])
    with bd_connection.get_connection() as connection:
        with connection.cursor() as cursor:
            print(f"get_iguales_distintos_count: {dao.get_iguales_distintos_count(cursor, 17, 152)}")