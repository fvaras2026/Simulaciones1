from collections.abc import Mapping

import bd_connection
import busy_cursor
import win_main

class ResultadoCargaParametros:
    def __init__(self, tabla_param, llave, valores, id_param_1, id_param_2=None):
        self.tabla_param = tabla_param
        self.llave = llave
        self.valores = valores
        if id_param_2:
            self.id_param_viejo = id_param_1
            self.id_param_nuevo = id_param_2
        else:
            self.id_param_viejo = None
            self.id_param_nuevo = id_param_1
        
        self.crea_resumen()

    def crea_resumen(self):
        connection = bd_connection.get_connection()
        with connection.cursor() as cursor, busy_cursor.BusyCursor():
            if self.id_param_viejo:
                self.param_viejo = self.get_info(cursor, self.id_param_viejo)
            self.param_nuevo = self.get_info(cursor, self.id_param_nuevo)

            self.num_registros_eliminados = 0
            self.num_registros_nuevos = self.param_nuevo['num_registros']
            self.num_registros_iguales = 0
            self.num_registros_diferentes = 0
            if self.id_param_viejo:
                self.num_registros_eliminados = self.get_eliminados(cursor, self.id_param_viejo, self.id_param_nuevo)
                self.num_registros_nuevos     = self.get_eliminados(cursor, self.id_param_nuevo, self.id_param_viejo)
                self.num_registros_iguales, self.num_registros_diferentes = self.get_iguales_diferentes(cursor)
                self.registros_modificados = self.get_registros_modificados(cursor)

        win_main.tkprintln('Resumen carga de parámetro creado')

    def get_info(self, cursor, id_param):
        sql = f'''
        select p.id, p.fecha_creacion, p.descripcion, count(*)
          from av30_proceso.param_compuesto p
          join {self.tabla_param} v on v.id_param = coalesce(p.id_ref, p.id)
         where p.id = %s
         group by 1, 2, 3
        '''
        # print('get_info', id_param)
        cursor.execute(sql, (id_param, ))
        row = list(cursor.fetchone())
        columnas = ['id', 'fecha_creacion', 'descripcion', 'num_registros']
        return {t[0]: t[1] for t in zip(columnas, row)}

    def get_eliminados(self, cursor, id_param_1, id_param_2):
        sql = f'''
        select count(*)
          from av30_proceso.param_compuesto p1
          join av30_proceso.param_compuesto p2
                on p2.id = %(id_param_2)s 
          join {self.tabla_param} v1
                on v1.id_param = coalesce(p1.id_ref, p1.id)
          left join {self.tabla_param} v2 
                on v2.id_param = coalesce(p2.id_ref, p2.id)
               and {self.get_condicion_llaves_iguales('v1', 'v2')}
         where p1.id = %(id_param_1)s
           and v2.id_param is null
        '''
        # print('eliminados', sql)
        cursor.execute(sql, {'id_param_1': id_param_1, 'id_param_2': id_param_2})
        return cursor.fetchone()[0]

    def get_iguales_diferentes(self, cursor):
        sql = f'''
        select sum(case when {self.get_condicion_valores_iguales('v1', 'v2')} then 1 else 0 end) as iguales,
               sum(case when {self.get_condicion_valores_distintos('v1', 'v2')} then 1 else 0 end) as distintos
          from av30_proceso.param_compuesto p1
          join av30_proceso.param_compuesto p2
                on p2.id = %s 
          join {self.tabla_param} v1
                on v1.id_param = coalesce(p1.id_ref, p1.id)
          join {self.tabla_param} v2 
                on v2.id_param = coalesce(p2.id_ref, p2.id)
               and {self.get_condicion_llaves_iguales('v1', 'v2')}
         where p1.id = %s
        '''
        # print('iguales diferentes', sql)
        cursor.execute(sql, (self.id_param_viejo, self.id_param_nuevo))
        row = cursor.fetchone()
        return (row[0], row[1])

    def get_registros_modificados(self, cursor):
        sql = f'''
        select {self.get_llave_modificados('v1')},
               {self.get_columnas_modificados('v1', 'v2')}
          from av30_proceso.param_compuesto p1
          join av30_proceso.param_compuesto p2
                on p2.id = %(id_param_nuevo)s
          join {self.tabla_param} v1
                on v1.id_param = coalesce(p1.id_ref, p1.id)
          join {self.tabla_param} v2 
                on v2.id_param = coalesce(p2.id_ref, p2.id)
               and {self.get_condicion_llaves_iguales('v1', 'v2')}
               and {self.get_condicion_valores_distintos('v1', 'v2')}
         where p1.id = %(id_param_viejo)s
         order by {self.get_llave_modificados('v1')}
         limit 200
        '''
        cursor.execute(sql, 
                       {'id_param_viejo': self.id_param_viejo, 
                        'id_param_nuevo': self.id_param_nuevo})
        return [row for row in cursor]

    def get_condicion_llaves_iguales(self, tabla1, tabla2):
        return self.get_condicion_columnas(tabla1, tabla2, self.llave, '=')

    def get_condicion_valores_iguales(self, tabla1, tabla2):
        return self.get_condicion_columnas(tabla1, tabla2, self.valores, '=')

    def get_condicion_valores_distintos(self, tabla1, tabla2):
        return self.get_condicion_columnas(tabla1, tabla2, self.valores, '<>')

    def get_condicion_columnas(self, tabla1, tabla2, columnas, comparador):
        condicion = ""
        conector = ""
        for col in columnas:
            c1 = f"{tabla1}.{col}"
            c2 = f"{tabla2}.{col}"
            if isinstance(columnas, Mapping):
                valor_default = columnas[col]
                if valor_default:
                    c1 = f"coalesce({c1}, {valor_default})"
                    c2 = f"coalesce({c2}, {valor_default})"
            condicion += f"{conector}{c1} {comparador} {c2}"
            conector = " and "

        return condicion

    def get_llave_modificados(self, alias):
        s = ''
        delim = ''
        for l in self.llave:
            s += f'{delim} {alias}.{l}'
            delim = ','
        return s

    def get_columnas_modificados(self, alias1, alias2):
        s = ''
        delim = ''
        for v in self.valores:
            s += f'{delim} {alias1}.{v}'
            delim = ','
            s += f'{delim} {alias2}.{v}'
        return s

if __name__ == '__main__':
    with bd_connection.get_connection():
        print('conectado a BD!')
        # TODO: agregar defaults asociados a cada valor (valores pasa a ser un diccionario)
        e = ResultadoCargaParametros(tabla_param = 'av30_param_terreno.valor_terreno', 
                                     llave = ('cod_comuna', 'cod_ah'),
                                     valores = ('valor', ),
                                     id_param_1 = 56, 
                                     id_param_2 = 103)
        print('param viejo:', e.param_viejo)
        print('param nuevo:', e.param_nuevo)
        print('# registros eliminados:', e.num_registros_eliminados)
        print('# registros nuevos:',     e.num_registros_nuevos)
        print('# registros iguales:',    e.num_registros_iguales)
        print('# registros diferentes:', e.num_registros_diferentes)
