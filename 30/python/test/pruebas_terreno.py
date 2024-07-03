import mysql.connector
import unittest

from bd_connection import get_connection
from bd_test import procesa_test

class FactorSuperficieTest(unittest.TestCase):
    def setUp(self) -> None:
        self.connection = get_connection()
        self.id_test = procesa_test(self.connection)

    def test_factor1():
        pass