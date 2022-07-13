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
            host='localhost',
            user='jnavarro',
            password='Da1jo4NT!') as connection:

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
        return '{}/{}[{}]'.format(self.rol, self.tipo[0], self.linea)


class LineasTerrenoTestCase(unittest.TestCase):
    def assert_lineas(self, columna):
        for linea in lineas.values():
            if linea.tipo[0] == 'T':
                self.assertEqual(linea.esperado[columna], linea.resultado[columna],
                                 '{}: error en {} para linea {}'.format(linea.prueba, columna, linea.key()))

    def test_superficie(self):
        self.assert_lineas('superficie')

    def test_area_homogenea(self):
        self.assert_lineas('cod_ah')

    def test_altura(self):
        self.assert_lineas('factor_altura')

    def test_comuna_ah(self):
        self.assert_lineas('factor_comuna_ah')

    def test_corrector_terreno(self):
        self.assert_lineas('factor_corrector_terreno')

    def test_excepcion(self):
        self.assert_lineas('factor_excepcion')

    def test_frente_fondo(self):
        self.assert_lineas('factor_frente_fondo')

    def test_guia_terreno(self):
        self.assert_lineas('factor_guia_terreno')

    def test_superficie(self):
        self.assert_lineas('factor_superficie')

    def test_valor_unitario(self):
        self.assert_lineas('valor_unitario')

    def test_avaluo(self):
        self.assert_lineas('avaluo')


class LineasConstruccionTestCase(unittest.TestCase):
    def assert_lineas(self, columna):
        for linea in lineas.values():
            if linea.tipo[0] == 'C':
                self.assertEqual(linea.esperado[columna], linea.resultado[columna],
                                 '{}: error en {} para linea {}'.format(linea.prueba, columna, linea.key()))

    # tests construccion

    def test_depreciacion(self):
        self.assert_lineas('factor_depreciacion')

    def test_guia_comercial(self):
        self.assert_lineas('factor_guia_comercial')

    def test_condicion(self):
        self.assert_lineas('factor_condicion')

    def test_corrector_comercial(self):
        self.assert_lineas('factor_corrector_comercial')

    def test_comunal(self):
        self.assert_lineas('factor_comunal')

    def test_otros(self):
        self.assert_lineas('factor_otros')

    def test_valor_unitario(self):
        self.assert_lineas('valor_unitario')

    def test_avaluo(self):
        self.assert_lineas('avaluo')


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