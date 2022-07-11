import unittest


def setUpModule():
    # aca hay que establecer la conexion a MySQL, y ejecutar el procedimiento
    print("setUp!")


class TerrenoTestCase(unittest.TestCase):
    def test_something(self):
        self.assertEqual(True, True)  # add assertion here

    def test_something2(self):
        self.assertEqual(True, True)  # add assertion here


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