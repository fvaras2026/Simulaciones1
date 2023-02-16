#!/usr/bin/python

import csv
import sys

archivoPredios = ""
columnas = []
# filtros = [] # debe ser un diccionario! (por ahora, filtro de comuna en duro)
comuna = ""
i = 1
while i < len(sys.argv):
  if sys.argv[i] == "-f":         # file
    i += 1
    archivoPredios = sys.argv[i]
  elif sys.argv[i] == "-c":       # columnas
    i += 1
    columnas += [sys.argv[i]]
  elif sys.argv[i] == "-m":       # comuna
    i += 1
    comuna = sys.argv[i]
  i += 1

file = open(archivoPredios)
csvreader = csv.reader(file, delimiter = '|')
header = next(csvreader)

# por ahora, filtro de comuna en duro
indiceComuna = header.index("CMN")
indices = [header.index(c) for c in columnas]
totales = [0 for c in columnas]

for row in csvreader:
  for i in range(len(columnas)):
    if comuna == "" or row[indiceComuna] == comuna:
      totales[i] += int(row[indices[i]].replace('.', '').strip())

for i in range(len(columnas)):
  print(columnas[i], ':', totales[i])
