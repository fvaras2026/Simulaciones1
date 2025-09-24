SQL_SELECT_TAREAS = '''
select id,
       id_proceso,
       cod_comuna,
       tarea,
       inicio,
       fin,
       duracion
  from avaluo30.tarea
 order by id desc
 limit 20
''' 

HEADERS_TAREAS = [
    'id',
    'id_proceso',
    'cod_comuna',
    'tarea',
    'inicio',
    'fin',
    'duracion'
]
