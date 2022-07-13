import mysql.connector
import unittest

id_result = None
lineas = None


queryLineas = '''
select p.nombre as prueba, l. *
  from avaluo20.prueba p
  join avaluo20.linea l
        on l.id_simulacion = p.id_simulacion
       and l.rol = p.rol
 union
select p.nombre as prueba, l. *
  from avaluo20.prueba p
  join avaluo20.linea l
        on l.id_simulacion = ?
       and l.rol = p.rol
 order by prueba, rol, tipo, num_linea, id_simulacion
'''


def setUpModule():
    with mysql.connector.connect(
            host="localhost",
            user="jnavarro",
            password="Da1jo4NT!") as connection:
        print("Conectado a MySQL (usuario='jnavarro')")

        cursor = connection.cursor()
        # args = [0, 0]
        # result = cursor.callproc('avaluo20.reav_test', args)
        cursor.callproc('avaluo20.reav_test')

        # obtenemos ultimo simulacion.id generado, dado que no esta funcionando
        # el parametro de salida
        cursor.execute('select max(id) from avaluo20.simulacion')
        global id_result
        id_result = cursor.fetchone()[0]

        cursor = connection.cursor(prepared=True)
        cursor.execute(queryLineas, (id_result,))
        column_names = [col[0] for col in cursor.description]
        data = [dict(zip(column_names, row)) for row in cursor.fetchall()]
        global lineas
        lineas = {}
        for row in data:
            key = (row['prueba'], row['rol'], row['tipo'], row['num_linea'])
            if key in lineas:
                linea = lineas[key]
            else:
                linea = Linea(row['prueba'], row['rol'], row['tipo'], row['num_linea'])
                lineas[key] = linea
            id_simulacion = row['id_simulacion']
            if id_simulacion == id_result:
                linea.resultado = row
            else:
                linea.esperado = row


class Linea:
    def __init__(self, prueba, rol, tipo, linea):
        self.prueba = prueba
        self.rol = rol
        self.tipo = tipo
        self.linea = linea
        self.esperado = None
        self.resultado = None

    def key(self):
        return "{}/{}[{}]".format(self.rol, self.tipo[0], self.linea)


class LineaTestCase(unittest.TestCase):
    def assertLinea(self, linea, columna):
        self.assertEqual(linea.esperado[columna], linea.resultado[columna],
                         "{}: error en {} paea linea {}".format(linea.prueba, columna, linea.key()))

    def test_terreno(self):
        for linea in lineas.values():
            if linea.tipo == 'T':
                self.assertTrue(linea.esperado != None,
                                 "{}: no hay resultado esperado para linea {}".format(
                                     linea.prueba, linea.key()))
                self.assertTrue(linea.resultado != None,
                                 "{}: no hay resultado para linea {}".format(
                                     linea.prueba, linea.key()))
                self.assertLinea(linea, 'superficie')
                self.assertLinea(linea, 'cod_ah')
                self.assertLinea(linea, 'factor_frente_fondo')
                self.assertLinea(linea, 'factor_excepcion')
                self.assertLinea(linea, 'factor_altura')
                self.assertLinea(linea, 'factor_comuna_ah')
                self.assertLinea(linea, 'factor_guia_terreno')
                self.assertLinea(linea, 'factor_corrector_terreno')
                self.assertLinea(linea, 'valor_unitario')
                self.assertLinea(linea, 'avaluo')


class PredioTestCase(unittest.TestCase):
    def test_something(self):
        self.assertEqual(True, True)  # add assertion here

    def test_something2(self):

        self.assertEqual(True, True)  # add assertion here


if __name__ == '__main__':

    testSuite = unittest.TestSuite()
    testSuite.addTest(unittest.makeSuite(LineaTestCase))
    testSuite.addTest(unittest.makeSuite(PredioTestCase))

    runner = unittest.TextTestRunner()
    runner.run(testSuite)