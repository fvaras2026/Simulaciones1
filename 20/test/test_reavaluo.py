import mysql.connector
import unittest

id_result = None
lineas = None
predios = None
contribuciones = None


queryLineas = '''
select p.nombre as prueba, l.*
  from avaluo20.prueba p
  join avaluo20.linea l
        on l.id_proceso = p.id_proceso
       and l.rol = p.rol
 union
select p.nombre as prueba, l.*
  from avaluo20.prueba p
  join avaluo20.linea l
        on l.id_proceso = ?
       and l.rol = p.rol
 order by prueba, rol, tipo, num_linea, id_proceso
'''


queryPredios = '''
select pr.nombre as prueba, p.*
  from avaluo20.prueba pr
  join avaluo20.predio p
        on p.id_proceso = pr.id_proceso
       and p.rol = pr.rol
 union
select pr.nombre as prueba, p.*
  from avaluo20.prueba pr
  join avaluo20.predio p
        on p.id_proceso = ?
       and p.rol = pr.rol
 order by prueba, rol, id_proceso
'''


queryContribuciones = '''
select pr.nombre as prueba, c.*
  from avaluo20.prueba pr
  join avaluo20.contribucion c
        on c.id_proceso = pr.id_proceso
       and c.rol = pr.rol
 union
select pr.nombre as prueba, c.*
  from avaluo20.prueba pr
  join avaluo20.contribucion c
        on c.id_proceso = ?
       and c.rol = pr.rol
 order by prueba, rol, id_proceso
'''


def lee_registros(connection, query):
    cursor = connection.cursor(prepared=True)
    cursor.execute(query, (id_result,))
    column_names = [col[0] for col in cursor.description]
    data = [dict(zip(column_names, row)) for row in cursor.fetchall()]
    registros = {}
    for row in data:
        prueba = row['prueba']
        rol = row['rol']
        tipo = None
        linea = None
        if 'num_linea' in row:
            tipo = row['tipo']
            linea = row['num_linea']
        key = (prueba, rol, tipo, linea)
        if key in registros:
            registro = registros[key]
        else:
            registro = Registro(prueba, rol, tipo, linea)
            registros[key] = registro
        id_proceso = row['id_proceso']
        if id_proceso == id_result:
            registro.resultado = row
        else:
            registro.esperado = row
    return registros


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
        cursor.execute('select max(id) from avaluo20.proceso')
        global id_result
        id_result = cursor.fetchone()[0]

        # carga de lineas
        global lineas
        lineas = lee_registros(connection, queryLineas)

        # carga de predios
        global predios
        predios = lee_registros(connection, queryPredios)

        # carga de contribuciones
        global contribuciones
        contribuciones = lee_registros(connection, queryContribuciones)


class Registro:
    def __init__(self, prueba, rol, tipo=None, linea=None):
        self.prueba = prueba
        self.rol = rol
        self.tipo = tipo
        self.linea = linea
        self.esperado = None
        self.resultado = None

    def key(self):
        k = self.rol
        if self.linea is not None:
            k = k + '/{}[{}]'.format(self.tipo[0], self.linea)
        return k


class LineasTerrenoTestCase(unittest.TestCase):
    def assert_lineas(self, columna, tolerancia=0):
        for linea in lineas.values():
            if linea.tipo[0] == 'T':
                if tolerancia > 0:
                    self.assertTrue(0 <= linea.esperado[columna] - linea.resultado[columna] <= tolerancia,
                                     '{}: error en {} para linea {}, {} != {}'.format(
                                         linea.prueba, 
                                         columna, 
                                         linea.key(),
                                         linea.esperado[columna],
                                         linea.resultado[columna]))
                else:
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
    def assert_lineas(self, columna, tolerancia=0):
        for linea in lineas.values():
            if linea.tipo[0] == 'C':
                if tolerancia > 0:
                    self.assertTrue(0 <= linea.esperado[columna] - linea.resultado[columna] <= tolerancia,
                                     '{}: error en {} para linea {}, {} != {}'.format(
                                         linea.prueba, 
                                         columna, 
                                         linea.key(),
                                         linea.esperado[columna],
                                         linea.resultado[columna]))
                else:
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
        self.assert_lineas('avaluo', 1)


class AvaluoTestCase(unittest.TestCase):
    def assert_predios(self, columna, tolerancia=0):
        for predio in predios.values():
            if tolerancia > 0:
                self.assertTrue(0 <= predio.esperado[columna] - predio.resultado[columna] <= tolerancia,
                                 '{}: error en {} para predio {}, {} != {}'.format(
                                     predio.prueba, 
                                     columna, 
                                     predio.key(), 
                                     predio.esperado[columna], 
                                     predio.resultado[columna]))
            else:
                self.assertEqual(predio.esperado[columna], predio.resultado[columna],
                                 '{}: error en {} para predio {}'.format(predio.prueba, columna, predio.key()))

    def test_avaluo_terreno(self):
        self.assert_predios('avaluo_terreno')

    def test_avaluo_construccion(self):
        self.assert_predios('avaluo_construccion', 500)

    def test_avaluo_global(self):
        self.assert_predios('avaluo_global')

    def test_factor_avaluo_global(self):
        self.assert_predios('factor_avaluo_global')

    def test_avaluo_partes(self):
        self.assert_predios('avaluo_partes', 2000)

    def test_avaluo_bienes_comunes(self):
        self.assert_predios('avaluo_bienes_comunes', 2)

    def test_avaluo_total(self):
        self.assert_predios('avaluo_total', 2000)


class AvaluoExentoTestCase(unittest.TestCase):
    def assert_predios(self, columna, tolerancia=0):
        for predio in predios.values():
            if tolerancia > 0:
                self.assertTrue(0 <= predio.esperado[columna] - predio.resultado[columna] <= tolerancia,
                                 '{}: error en {} para predio {}, {} != {}'.format(
                                     predio.prueba, 
                                     columna, 
                                     predio.key(), 
                                     predio.esperado[columna], 
                                     predio.resultado[columna]))
            else:
                self.assertEqual(predio.esperado[columna], predio.resultado[columna],
                                 '{}: error en {} para predio {}'.format(predio.prueba, columna, predio.key()))

    def test_avaluo_exento_comuna(self):
        self.assert_predios('avaluo_exento_comuna', 2000)

    def test_avaluo_exento_factor(self):
        self.assert_predios('avaluo_exento_factor', 2000)

    def test_avaluo_exento_partes(self):
        self.assert_predios('avaluo_exento_partes', 2000)

    def test_avaluo_exento_habitacional(self):
        self.assert_predios('avaluo_exento_habitacional', 2000)

    def test_avaluo_exento_total(self):
        self.assert_predios('avaluo_exento_total', 2000)


class ContribucionTestCase(unittest.TestCase):
    def assert_contribuciones(self, columna):
        for contribucion in contribuciones.values():
            self.assertEqual(contribucion.esperado[columna], contribucion.resultado[columna],
                             '{}: error en {} para predio {}'.format(contribucion.prueba, columna, contribucion.key()))

    def test_cuota_comparacion(self):
        self.assert_contribuciones('cuota_comparacion')

    def test_cuota_base(self):
        self.assert_contribuciones('cuota_base')

    def test_cuota_sin_alza_gradual(self):
        self.assert_contribuciones('cuota_sin_benef_alza_gradual')

    def test_cuota_adicional(self):
        self.assert_contribuciones('cuota_adicional')

    def test_cuota_sobretasa(self):
        self.assert_contribuciones('cuota_sobretasa')

    def test_cuota_neta_bam(self):
        self.assert_contribuciones('cuota_neta_bam')

    def test_cuota_adicional_bam(self):
        self.assert_contribuciones('cuota_adicional_bam')

    def test_cuota_sobretasa_bam(self):
        self.assert_contribuciones('cuota_sobretasa_bam')

    def test_cuota_neta1(self):
        self.assert_contribuciones('cuota_neta1')

    def test_cuota1_concepto(self):
        self.assert_contribuciones('cuota1_concepto')

    def test_cuota1(self):
        self.assert_contribuciones('cuota1')

    def test_cuota_neta2(self):
        self.assert_contribuciones('cuota_neta2')

    def test_cuota2_concepto(self):
        self.assert_contribuciones('cuota2_concepto')

    def test_cuota2(self):
        self.assert_contribuciones('cuota2')


if __name__ == '__main__':

    testSuite = unittest.TestSuite()
    testSuite.addTest(unittest.makeSuite(LineasTerrenoTestCase))
    testSuite.addTest(unittest.makeSuite(LineasConstruccionTestCase))
    testSuite.addTest(unittest.makeSuite(AvaluoTestCase))
    testSuite.addTest(unittest.makeSuite(AvaluoExentoTestCase))
    testSuite.addTest(unittest.makeSuite(ContribucionTestCase))

    runner = unittest.TextTestRunner()
    runner.run(testSuite)