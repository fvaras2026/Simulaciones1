import mysql.connector
import unittest

from bd_connection import get_connection
from bd_test import procesa_test

query = '''
select tp.rol,
       l0.factor_superficie,
       l1.factor_superficie,
       tp.descripcion 
  from av30_proceso.proceso t1
  join av30_proceso.proceso t0
        on t0.id = t1.id_test_base
  join av30_proceso.test_predio tp
        on tp.id_test = t1.id_test
       and tp.prueba = 'factor superficie'
       and tp.subprueba = %s
  join av30_simulacion.linea_terreno l0
        on l0.id_proceso = t0.id 
       and l0.rol = tp.rol
  join av30_simulacion.linea_terreno l1
        on l1.id_proceso = t1.id 
       and l1.rol = tp.rol
       and l1.num_linea = l0.num_linea
       and not l1.factor_superficie <=> l0.factor_superficie
 where t1.id = %s
'''

class FactorSuperficieTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.connection = get_connection()
        cls.id_test = procesa_test(cls.connection)

    @classmethod
    def tearDownClass(cls):
        cls.connection.close()

    def test_factor1(self):
        self.diferencias('factor 1')

    def test_factor_varios_tramos(self):
        self.diferencias('varios tramos')

    def test_factor_hijo(self):
        pass

    def diferencias(self, subprueba):
        with self.connection.cursor() as cursor:
            cursor.execute(query, (subprueba, self.id_test))
            for rol, fs0, fs1, text in cursor.fetchall():
                self.assertEqual(fs0, fs1, 'Diferencia en factor superficie para predio {}: {}'.format(rol, text))

if __name__ == '__main__':
    unittest.main()