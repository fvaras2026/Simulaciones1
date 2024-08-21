from collections.abc import Mapping

import busy_cursor
import win_main

from bd.bd_connection import get_connection
import bd.dao_param as dao_param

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
        
        self.dao_compara_param = dao_param.DaoComparaParam(tabla_param, llave, valores)

        self.crea_resumen()

    def crea_resumen(self):
        connection = get_connection()
        with connection.cursor() as cursor, busy_cursor.BusyCursor():
            if self.id_param_viejo:
                self.param_viejo = self.get_info(cursor, self.id_param_viejo)
            self.param_nuevo = self.get_info(cursor, self.id_param_nuevo)

            self.num_registros_eliminados = 0
            self.num_registros_nuevos = self.param_nuevo['num_registros']
            self.num_registros_iguales = 0
            self.num_registros_diferentes = 0
            if self.id_param_viejo:
                self.num_registros_eliminados = self.get_diferencia_count(cursor, self.id_param_viejo, self.id_param_nuevo)
                self.num_registros_nuevos     = self.get_diferencia_count(cursor, self.id_param_nuevo, self.id_param_viejo)
                self.num_registros_iguales, self.num_registros_diferentes = self.get_iguales_distintos_count(cursor)
                self.registros_modificados = self.get_registros_modificados(cursor)

        win_main.tkprintln('Resumen carga de parámetro creado')

    def get_info(self, cursor, id_param):
        return dao_param.get_info_param(cursor, self.tabla_param, id_param)

    def get_diferencia_count(self, cursor, id_param_1, id_param_2):
        return self.dao_compara_param.get_diferencia_count(cursor, id_param_1, id_param_2)

    def get_iguales_distintos_count(self, cursor):
        return self.dao_compara_param.get_iguales_distintos_count(cursor, self.id_param_viejo, self.id_param_nuevo)

    def get_registros_modificados(self, cursor):
        return self.dao_compara_param.get_registros_modificados(cursor, self.id_param_viejo, self.id_param_nuevo)

    '''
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
    '''
