import mysql.connector
import unittest

def setUpModule():
    with mysql.connector.connect(
            host="localhost",
            user="jnavarro",
            password="Da1jo4NT!",
    ) as connection:
        print("Conectado a MySQL (usuario='jnavarro')")

        cursor = connection.cursor()
        # args = [0, 0]
        # result = cursor.callproc('avaluo20.reav_test', args)
        cursor.callproc('avaluo20.reav_test')

        # obtenemos ultimo simulacion.id generado, dado que no esta funcionando
        # el parametro de salida
        cursor.execute('select max(id) from avaluo20.simulacion')
        global idSimulacionTest
        idSimulacionTest = cursor.fetchone()[0]
        # print(idSimulacionTest)

class TerrenoTestCase(unittest.TestCase):
    def test_something(self):
        self.assertEqual(True, True)  # add assertion here

    def test_something2(self):
        self.assertEqual(idSimulacionTest, idSimulacionTest)  # add assertion here


class ConstruccionTestCase(unittest.TestCase):
    def test_something(self):
        self.assertEqual(True, True)  # add assertion here

    def test_something2(self):

        self.assertEqual(True, True)  # add assertion here


if __name__ == '__main__':

    testSuite = unittest.TestSuite()
    testSuite.addTest(unittest.makeSuite(TerrenoTestCase))
    testSuite.addTest(unittest.makeSuite(ConstruccionTestCase))

    runner = unittest.TextTestRunner()
    runner.run(testSuite)