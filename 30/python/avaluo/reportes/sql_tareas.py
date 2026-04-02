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
