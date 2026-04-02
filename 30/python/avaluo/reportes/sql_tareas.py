COLUMNAS_TAREAS = [
      # titulo, label, contenido
      ['tarea',              'main', 't.id'],
      ['proc',               'main', 't.id_proceso'],
      ['sim',                'main', 's.simulacion'],
      ['dirección regional', 'main', 'dr.nombre'],
      ['cod comuna',         'main', 't.cod_comuna'],
      ['comuna',             'main', 'c.nombre'],
      ['tarea',              'main', 't.tarea'],
      ['inicio',             'main', 'left(t.inicio, 23)'],
      ['fin',                'main', 'left(t.fin, 23)'],
      ['duración (s)',       'main', 'round(t.duracion / 1000)'],
]

FROM_TAREAS = '''
  from avaluo30.tarea t
  join av30_proceso.proceso s 
        on s.id = t.id_proceso
  left join av30_general.comuna c
        on c.codigo = t.cod_comuna
  left join av30_general.direccion_regional dr 
        on dr.codigo = c.cod_direccion_regional
 where s.simulacion >= 0
'''

FIN_TAREAS = '''
 order by t.id desc
 limit {num_tareas}
'''

# tiempos simulaciones
DURACION_SIMULACIONES = '''
select round(s.simulacion) simulacion,
       count(*),
       min(t.inicio),
       max(t.fin),
       round(timestampdiff(microsecond, min(t.inicio), max(t.fin)) / 1000000, 2) as duracion_segundos,
       round(timestampdiff(second, min(t.inicio), max(t.fin)) / 60, 2) as duracion_minutos
  from avaluo30.tarea t
  join av30_proceso.proceso s 
        on s.id = t.id_proceso
 where s.simulacion >= 0
       {simulacion}
 group by 1
 order by 1 desc
'''

HEADERS_DURACION_SIMULACIONES = ['sim', '# tareas', 'inicio', 'fin', 'duración (s)', 'duración (min)']

# tiempos tareas
DURACION_TAREAS = '''
select s.simulacion,
       t.tarea,
       count(*),
       round(sum(t.duracion) / 1000) as duracion
  from avaluo30.tarea t
  join av30_proceso.proceso s 
        on s.id = t.id_proceso
 where s.simulacion >= 0
       {simulacion}
 group by 1, 2
 order by 1 desc, 4 desc, 2
'''

HEADERS_DURACION_TAREAS = ['sim', 'tarea', '# ejecuciones', 'duración (s)']
