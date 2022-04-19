#!/usr/bin/python

import csv
import sys

def getInt(row, indice):
  return int(row[indice].replace('.', '').strip())

archivoPredios = ""
# filtros = [] # debe ser un diccionario! (por ahora, filtro de comuna en duro)
comuna = ""
i = 1
while i < len(sys.argv):
  if sys.argv[i] == "-f":         # file
    i += 1
    archivoPredios = sys.argv[i]
  elif sys.argv[i] == "-m":       # comuna
    i += 1
    comuna = sys.argv[i]
  i += 1

file = open(archivoPredios)
csvreader = csv.reader(file, delimiter = '|')
header = next(csvreader)

# por ahora, filtro de comuna en duro
indiceComuna = header.index("CMN")
indiceAvaluo = header.index("MON-AVL-TOT")
indiceExento = header.index("MON-AVL-EXE")
indicePredio = header.index("PRD")
indiceVigencia = header.index("VGN-INI")

countPredios = 0
countAfectos = 0

for row in csvreader:
  if ((comuna == "" or row[indiceComuna] == comuna) and
      getInt(row, indicePredio) < 70000 and
      getInt(row, indiceVigencia) < 20221):
    countPredios += 1
    if getInt(row, indiceAvaluo) > getInt(row, indiceExento):
      countAfectos += 1

print("predios:", countPredios)
print("afectos:", countAfectos)
print("exentos:", countPredios - countAfectos)
